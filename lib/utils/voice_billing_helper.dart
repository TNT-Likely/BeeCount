import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../l10n/app_localizations.dart';
import '../pages/ai/task_center/ai_task_center_page.dart';
import '../pages/shared/feedback/recording_progress_dialog.dart';
import '../services/ai/task_center/ai_task_models.dart';
import '../services/ai/task_center/ai_task_providers.dart';
import '../services/ai/voice_transcript_preview.dart';
import '../providers.dart';
import '../providers/ai_config_providers.dart';
import '../providers/voice_billing_providers.dart';
import '../services/system/logger_service.dart';
import '../ai/providers/ai_provider_manager.dart';
import '../ai/providers/ai_provider_config.dart';
import '../services/data/tag_seed_service.dart';
import '../pages/shared/dialogs/app_dialogs.dart';
import 'package:beecount_ui/beecount_ui.dart';
import '../styles/tokens.dart';

/// 语音记账帮助类
class VoiceBillingHelper {
  /// 启动语音记账
  static Future<void> startVoiceBilling(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);

    try {
      // 0. 确保 AI 配置已加载完成（修复首次使用报错问题）
      await ref.read(aiConfigProvider.notifier).ensureLoaded();
      // 确保语音记账设置（触发方式 / 静音阈值）已加载
      await ref.read(voiceBillingSettingsProvider.notifier).ensureLoaded();

      // 检查AI是否启用
      final aiConfig = ref.read(aiConfigProvider);
      if (!aiConfig.enabled) {
        if (!context.mounted) return;
        showBeeToast(context, l10n.fabActionVoiceDisabled,
            tone: BeeTone.warning);
        return;
      }

      // Check the selected speech provider before asking for microphone access.
      final speechProvider = await AIProviderManager.getProviderForCapability(
        AICapabilityType.speech,
      );
      final localSpeech = speechProvider?.isOnDevice == true;
      final speechReady = localSpeech
          ? await AIProviderManager.isOnDeviceReady(AICapabilityType.speech)
          : speechProvider?.isValid == true;
      if (!speechReady) {
        if (!context.mounted) return;
        showBeeToast(
            context,
            localSpeech
                ? l10n.aiOnDeviceSpeechRecovery
                : l10n.fabActionVoiceDisabled,
            tone: BeeTone.warning);
        return;
      }

      // 语音记账在转写后还需要文本模型提取账单；未配置时提前提醒，避免录完才报错。
      final textProvider = await AIProviderManager.getProviderForCapability(
        AICapabilityType.text,
      );
      final localText = textProvider?.isOnDevice == true;
      final textReady = localText
          ? await AIProviderManager.isOnDeviceReady(AICapabilityType.text,
              modelId: textProvider!.textModel)
          : textProvider?.isValid == true;
      if (!textReady) {
        if (!context.mounted) return;
        showBeeToast(
          context,
          localText
              ? l10n.aiOnDeviceRecovery
              : l10n.aiProviderNotConfiguredText,
          tone: BeeTone.warning,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      // 1. 检查并请求麦克风权限
      var status = await Permission.microphone.status;
      logger.info('VoiceBilling', '======== 语音记账权限检查 ========');
      logger.info('VoiceBilling', '当前麦克风权限状态: $status');
      logger.info('VoiceBilling', '权限详情:');
      logger.info('VoiceBilling', '  - isGranted: ${status.isGranted}');
      logger.info('VoiceBilling', '  - isDenied: ${status.isDenied}');
      logger.info('VoiceBilling',
          '  - isPermanentlyDenied: ${status.isPermanentlyDenied}');
      logger.info('VoiceBilling', '  - isRestricted: ${status.isRestricted}');
      logger.info('VoiceBilling', '  - isLimited: ${status.isLimited}');
      logger.info('VoiceBilling', '  - isProvisional: ${status.isProvisional}');

      // iOS 特殊处理：如果被限制（设备管理策略），引导用户检查设备设置
      if (status.isRestricted) {
        logger.warning('VoiceBilling', '麦克风权限被设备管理策略限制');
        if (!context.mounted) return;
        showBeeToast(
            context, AppLocalizations.of(context).voiceMicPermissionRestricted,
            tone: BeeTone.warning);
        return;
      }

      // Android 特殊处理：如果权限被永久拒绝，引导用户去设置
      if (status.isPermanentlyDenied) {
        logger.info('VoiceBilling', 'Android 权限被永久拒绝，弹出引导对话框');
        if (!context.mounted) return;
        final shouldOpenSettings = await AppDialog.confirm<bool>(
          context,
          title: l10n.voiceRecordingPermissionDeniedTitle,
          message: l10n.voiceRecordingPermissionDeniedMessage,
          okLabel: l10n.commonGoSettings,
          cancelLabel: l10n.commonCancel,
        );

        if (shouldOpenSettings == true) {
          logger.info('VoiceBilling', '用户选择前往设置');
          await openAppSettings();
        }
        return;
      }

      // 如果权限未授予，请求权限（iOS 和 Android 首次都会弹出系统对话框）
      if (!status.isGranted) {
        logger.info('VoiceBilling', '权限未授予，发起权限请求...');
        status = await Permission.microphone.request();
        logger.info('VoiceBilling', '请求后的权限状态: $status');
        logger.info('VoiceBilling', '  - isGranted: ${status.isGranted}');
        logger.info('VoiceBilling', '  - isDenied: ${status.isDenied}');

        if (!status.isGranted) {
          logger.warning('VoiceBilling', '用户拒绝了权限请求');
          if (!context.mounted) return;
          // 用户拒绝后，显示提示
          showBeeToast(context, l10n.voiceRecordingPermissionDenied,
              tone: BeeTone.warning);
          return;
        }
      }

      logger.info('VoiceBilling', '✓ 麦克风权限已授予，准备开始录音');
      logger.info('VoiceBilling', '================================');

      // 2. 创建录音器
      final recorder = AudioRecorder();

      // 3. 准备录音文件路径（WAV，兼容传统 STT /audio/transcriptions）
      final tempDir = await getTemporaryDirectory();
      final audioPath =
          '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.wav';

      // 4. 显示录音对话框（按用户配置的触发方式：自动检测 / 按住说话）
      if (!context.mounted) return;
      final settings = ref.read(voiceBillingSettingsProvider);
      showBeeDialogRoute(context,
          dismissible: false,
          builder: (dialogContext) => _VoiceRecordingDialog(
                audioPath: audioPath,
                recorder: recorder,
                previewProvider: localSpeech ? null : speechProvider,
                triggerMode: settings.triggerMode,
                silenceTimeoutMs: settings.silenceTimeoutMs,
              ));
    } catch (e) {
      if (!context.mounted) return;
      showBeeToast(context, l10n.voiceRecordingStartFailed(e.toString()),
          tone: BeeTone.error);
    }
  }
}

/// 语音录音对话框（私有）
class _VoiceRecordingDialog extends ConsumerStatefulWidget {
  final String audioPath;
  final AudioRecorder recorder;
  final AIServiceProviderConfig? previewProvider;

  /// 触发方式：自动检测停顿 / 按住说话
  final VoiceTriggerMode triggerMode;

  /// 自动检测模式下的静音判定阈值（毫秒）
  final int silenceTimeoutMs;

  const _VoiceRecordingDialog({
    required this.audioPath,
    required this.recorder,
    required this.previewProvider,
    required this.triggerMode,
    required this.silenceTimeoutMs,
  });

  @override
  ConsumerState<_VoiceRecordingDialog> createState() =>
      _VoiceRecordingDialogState();
}

class _VoiceRecordingDialogState extends ConsumerState<_VoiceRecordingDialog> {
  // 静音检测相关阈值（自动检测模式）。抽为常量便于统一调参。
  /// 起始静音判定（开场多少秒无语音则认为"没说话"）
  static const int _kStartSilenceTimeoutSec = 3;

  /// 最长录音时长上限（秒），防止静音检测失效导致永不停止
  static const int _kMaxRecordingSec = 60;

  /// 音量归一化阈值（约 -25dB），超过才计入"有声"
  static const double _kSoundThreshold = 0.58;

  /// 连续多少帧（每帧 100ms）有声才判定"开始说话"
  static const int _kConsecutiveSoundFrames = 5;

  /// 按住说话最短有效时长（毫秒），低于此值视为误触丢弃
  static const int _kMinHoldMs = 500;

  bool _closed = false;
  bool _discarding = false;
  bool _isRecording = false;
  bool _isProcessing = false;
  final _saving = ValueNotifier(false);
  String? _status;
  String? _recognizedText;
  String? _errorMessage;
  int _duration = 0;
  final _levels = List<double>.filled(41, 0);
  VoiceTranscriptPreview? _preview;
  String? _previewText;
  Timer? _clock;
  int? _pointer;
  DateTime? _lastSoundTime;
  bool _hasSpoken = false;
  int _consecutiveSoundCount = 0;
  Timer? _silenceTimer;
  Timer? _amplitudeTimer;

  /// 按住说话：是否正在长按录音
  bool _isHolding = false;

  /// 录音是否正在启动中（recorder.start 在途）。
  /// 用于守卫快速「按-松-按」时对同一 recorder 并发调用 start()。
  bool _isStarting = false;

  /// 本次录音开始时间（用于按住说话的最短时长判定）
  DateTime? _recordStartTime;

  bool get _isHoldToTalk => widget.triggerMode == VoiceTriggerMode.holdToTalk;

  @override
  void initState() {
    super.initState();
    // 自动检测模式：弹窗打开即录音。按住说话模式：等待用户长按再录。
    if (!_isHoldToTalk) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startRecording();
      });
    }
  }

  void _stopMonitoring() {
    _clock?.cancel();
    _silenceTimer?.cancel();
    _amplitudeTimer?.cancel();
    _preview?.stop();
    _preview = null;
    _previewText = null;
  }

  void _closeRecording() {
    if (_closed) return;
    _closed = true;
    _pointer = null;
    _isHolding = false;
    _stopMonitoring();
    if (_isRecording || _isStarting) {
      _isRecording = false;
      // record 串行执行 start / cancel / dispose，覆盖启动中退出的情况。
      unawaited(_cancelRecorder());
    }
  }

  Future<void> _cancelRecorder() async {
    try {
      await widget.recorder.cancel();
    } catch (_) {
      // 录音设备可能已被系统打断。
    }
  }

  @override
  void dispose() {
    _closeRecording();
    widget.recorder.dispose();
    _saving.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (_closed || !mounted) return;
    _isStarting = true;
    final l10n = AppLocalizations.of(context);
    try {
      // 本机转写和智谱等云端 ASR 都使用 16 kHz 单声道 WAV。
      await widget.recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: widget.audioPath,
      );

      if (_closed || !mounted) return;
      final now = DateTime.now();
      setState(() {
        _isRecording = true;
        _status = l10n.voiceRecordingInProgress;
        _lastSoundTime = now;
        _recordStartTime = now;
      });

      final provider = widget.previewProvider;
      if (provider != null) {
        _preview = VoiceTranscriptPreview(
          source: File(widget.audioPath),
          provider: provider,
          transcribe: ref.read(voicePreviewTranscriberProvider),
          onText: (text) {
            if (mounted && _isRecording) setState(() => _previewText = text);
          },
        );
      }
      _startTimer();
      _startAmplitudeMonitoring();
      // 仅自动检测模式跑静音检测；按住说话靠松手结束，不做自动截断。
      if (!_isHoldToTalk) {
        _startSilenceDetection();
      }
    } catch (e) {
      if (_closed || !mounted) return;
      setState(() {
        _isHolding = false;
        _status = l10n.voiceRecordingFailed(e.toString());
      });
      // 按住说话分支 UI 不渲染 _status,启动失败时直接 toast 兜底,避免零反馈。
      if (_isHoldToTalk) {
        showBeeToast(context, l10n.voiceRecordingFailed(e.toString()),
            tone: BeeTone.error);
      }
    } finally {
      _isStarting = false;
    }
  }

  void _startTimer() {
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isRecording || !mounted) return;
      setState(() => _duration++);
      // 最长录音保护(两模式共用)：静音检测只在自动模式跑,按住说话靠此处兜底,
      // 防止长按几分钟产出超大 WAV、上传超时。
      if (_duration >= _kMaxRecordingSec) {
        if (_hasSpoken || _isHoldToTalk) {
          _stopAndProcess();
        } else {
          final l10n = AppLocalizations.of(context);
          _popWithToast(l10n.voiceRecordingNoSpeech);
        }
        return;
      }
    });
  }

  void _startAmplitudeMonitoring() {
    _amplitudeTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (!mounted || !_isRecording) {
        timer.cancel();
        return;
      }

      try {
        final amplitude = await widget.recorder.getAmplitude();
        if (!mounted || !_isRecording || !timer.isActive) {
          timer.cancel();
          return;
        }

        final current = amplitude.current;
        final normalizedAmplitude = ((current + 60) / 60).clamp(0.0, 1.0);

        setState(() {
          _levels.setRange(0, _levels.length - 1, _levels, 1);
          _levels.last = normalizedAmplitude;
        });
        // 按住说话由用户主动控制结束，短句无需连续半秒大声说话。
        // 自动模式的开口、停顿阈值保持不变。
        final audible = _isHoldToTalk
            ? current > -35
            : normalizedAmplitude > _kSoundThreshold;
        if (audible) {
          _consecutiveSoundCount++;
          if (_consecutiveSoundCount >=
              (_isHoldToTalk ? 3 : _kConsecutiveSoundFrames)) {
            _lastSoundTime = DateTime.now();
            if (!_hasSpoken) {
              setState(() {
                _hasSpoken = true;
              });
              _preview?.start();
              logger.info('VoiceRecording', '检测到用户开始说话');
            }
          }
        } else {
          _consecutiveSoundCount = 0;
        }
      } catch (e) {
        // 忽略错误
      }
    });
  }

  void _startSilenceDetection() {
    final startTime = DateTime.now();

    _silenceTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || !_isRecording) {
        timer.cancel();
        return;
      }

      final now = DateTime.now();

      // 注：最长录音上限已统一挪到 _startTimer(两模式共用),此处只管静音判定。

      if (!_hasSpoken) {
        if (now.difference(startTime).inSeconds >= _kStartSilenceTimeoutSec) {
          timer.cancel();
          if (mounted) {
            final l10n = AppLocalizations.of(context);
            _popWithToast(l10n.voiceRecordingNoSpeech);
          }
        }
      } else {
        final lastSound = _lastSoundTime;
        if (lastSound != null &&
            now.difference(lastSound).inMilliseconds >=
                widget.silenceTimeoutMs) {
          timer.cancel();
          _stopAndProcess();
        }
      }
    });
  }

  /// 按住说话：长按开始录音
  Future<void> _onHoldStart() async {
    // 守卫覆盖「启动中」窗口：快速 按-松-按 时,第二次按下若仅看 _isRecording/
    // _isProcessing 均为 false 会放行,对同一 recorder 并发调 start()。
    if (_closed ||
        _discarding ||
        _isRecording ||
        _isProcessing ||
        _isStarting) {
      return;
    }
    setState(() => _isHolding = true);
    await _startRecording();
    // 竞态修复：录音已启动但启动期间用户已松手，丢弃 orphan 录音。
    // 限定 _isRecording，避免启动失败(catch 已 toast)时再叠一条"过短"提示。
    if (!_closed && !_isHolding && _isRecording) {
      await _discardRecording();
      // 与正常 <500ms 路径体验一致：丢弃时提示录音过短。
      if (!_closed && mounted) {
        final l10n = AppLocalizations.of(context);
        showBeeToast(context, l10n.voiceRecordingTooShort,
            tone: BeeTone.warning);
      }
    }
  }

  /// 按住说话：松手结束。录音过短视为误触丢弃，否则送识别。
  Future<void> _onHoldEnd({bool cancelled = false}) async {
    if (!_isHolding) return;
    setState(() => _isHolding = false);
    if (!_isRecording) return;

    final start = _recordStartTime;
    final tooShort = start != null &&
        DateTime.now().difference(start).inMilliseconds < _kMinHoldMs;
    if (tooShort || cancelled) {
      await _discardRecording();
      if (!cancelled && mounted && !_closed) {
        final l10n = AppLocalizations.of(context);
        showBeeToast(context, l10n.voiceRecordingTooShort,
            tone: BeeTone.warning);
      }
      return;
    }
    await _stopAndProcess();
  }

  /// 按住时间过短或手势被中断，丢弃录音并允许重试。
  Future<void> _discardRecording() async {
    _discarding = true;
    _stopMonitoring();
    setState(() {
      _levels.fillRange(0, _levels.length, 0);
      _consecutiveSoundCount = 0;
      _isRecording = false;
      _hasSpoken = false;
      _duration = 0;
    });
    await _cancelRecorder();
    _discarding = false;
  }

  String? _activeTaskId;
  bool _movedToBackground = false;

  /// 关闭语音弹窗并在根 Overlay 上弹出轻提示（避免 pop 后用失效 context 或
  /// NavigatorState.context 找不到 Overlay 导致提示被静默吞掉）。
  void _popWithToast(
    String message, {
    BeeTone tone = BeeTone.neutral,
    Duration duration = const Duration(seconds: 2),
  }) {
    final nav = Navigator.of(context);
    final overlay = Navigator.of(context, rootNavigator: true).overlay;
    nav.pop();
    if (overlay != null) {
      showBeeToastOnOverlay(overlay, message, tone: tone, duration: duration);
    }
  }

  Future<void> _stopAndProcess() async {
    if (!_isRecording) return;
    _stopMonitoring();

    final l10n = AppLocalizations.of(context);
    final backgroundMode = ref.read(smartBillingBackgroundModeProvider);
    final reviewMode = ref.read(smartBillingReviewBeforeSaveProvider);
    _saving.value = false;
    _activeTaskId = null;
    _movedToBackground = false;
    setState(() {
      _isRecording = false;
      _isProcessing = !backgroundMode;
      _errorMessage = null;
      _status = l10n.voiceRecordingProcessing;
    });

    try {
      await widget.recorder.stop();

      final audioFile = File(widget.audioPath);
      final currentLedger = await ref.read(currentLedgerProvider.future);
      if (currentLedger == null) {
        throw Exception(l10n.voiceRecordingNoLedger);
      }

      final queue = ref.read(aiTaskQueueServiceProvider);
      final taskId = await queue.enqueueAudio(
        audioFile: audioFile,
        ledgerId: currentLedger.id,
        ledgerName: currentLedger.name,
        billingTypes: [
          TagSeedService.billingTypeVoice,
          TagSeedService.billingTypeAi,
        ],
        reviewBeforeSave: reviewMode,
      );
      if (mounted) {
        setState(() {
          _activeTaskId = taskId;
        });
      } else {
        _activeTaskId = taskId;
      }

      if (backgroundMode) {
        if (!mounted) return;
        _popWithToast(
          reviewMode
              ? l10n.aiTaskToastQueuedReview
              : l10n.aiTaskToastQueuedAuto,
          tone: BeeTone.neutral,
        );
        return;
      }

      logger.info('VoiceRecording', '等待任务队列处理语音: $taskId');
      final done = await queue.waitForTask(taskId);
      if (_movedToBackground || !mounted) return;
      if (done == null || done.task.status == AiTaskStatus.cancelled) return;

      final recognizedText = done.task.rawText;
      if (recognizedText != null && recognizedText.isNotEmpty) {
        setState(() {
          _recognizedText = recognizedText;
        });
      }

      final nav = Navigator.of(context);

      if (done.task.status == AiTaskStatus.pendingReview) {
        final pending = done.pendingDrafts;
        nav.pop();
        if (!nav.mounted) return;
        if (pending.isNotEmpty) {
          await nav.push(
            MaterialPageRoute<void>(
              builder: (_) => AiTaskCenterPage(
                initialTab: AiTaskCenterTab.pending,
                focusTaskId: taskId,
              ),
            ),
          );
        }
        return;
      }

      if (done.task.status == AiTaskStatus.autoBooked) {
        final drafts = done.drafts;
        if (drafts.isEmpty) {
          _popWithToast(l10n.voiceRecordingSuccess, tone: BeeTone.success);
          return;
        }
        final first = drafts.first;
        final typeText =
            first.type == 'income' ? l10n.aiTypeIncome : l10n.aiTypeExpense;
        final total = drafts.fold<double>(0, (s, d) => s + d.amount.abs());
        final amountStr = total.toStringAsFixed(2);
        final toast = drafts.length > 1
            ? '${l10n.aiOcrSuccess(typeText, amountStr)} × ${drafts.length}'
            : l10n.aiOcrSuccess(typeText, amountStr);
        _popWithToast(toast, tone: BeeTone.success);
        return;
      }

      if (done.task.status == AiTaskStatus.noBill) {
        final msg = recognizedText != null && recognizedText.isNotEmpty
            ? l10n.voiceRecordingNoInfoDetected(recognizedText)
            : l10n.voiceRecordingNoInfo;
        _popWithToast(
          msg,
          tone: BeeTone.warning,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      setState(() {
        _isProcessing = false;
        _errorMessage = l10n.voiceRecordingRecognizeFailed(
            done.task.errorMessage ?? l10n.aiOcrCheckLog);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = l10n.voiceRecordingRecognizeFailed(e.toString());
      });
    } finally {
      try {
        await File(widget.audioPath).delete();
      } catch (_) {}
    }
  }

  /// 识别结果展示块（处理中）。
  Widget _buildRecognizedTextBlock() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BeeTokens.surface(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: BeeTokens.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.voiceRecordingResultLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: ref.watch(primaryColorProvider),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _recognizedText!,
            style: TextStyle(
              fontSize: 14,
              color: BeeTokens.textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timerLabel(AppLocalizations l10n) {
    final minutes = (_duration ~/ 60).toString().padLeft(2, '0');
    final seconds = (_duration % 60).toString().padLeft(2, '0');
    return Row(children: [
      DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isRecording
              ? const Color(0xffe96a4c)
              : BeeCardTheme.of(context).divider,
        ),
        child: const SizedBox.square(dimension: 7),
      ),
      const SizedBox(width: 6),
      Text('$minutes:$seconds',
          semanticsLabel: l10n.voiceRecordingDuration(_duration),
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()])),
    ]);
  }

  Widget _recordingContent(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final scale = MediaQuery.textScalerOf(context);
    final preview = _previewText;
    final hold = _isHoldToTalk;
    final hint = !hold
        ? l10n.voiceRecordingAutoHintSpoken
        : (_isRecording
            ? l10n.voiceRecordingReleaseToFinish
            : l10n.voiceRecordingHoldHint);
    final waiting = hold && !_isRecording
        ? l10n.voiceRecordingHoldWaiting
        : (_hasSpoken
            ? l10n.voiceRecordingInProgress
            : l10n.voiceRecordingAutoHintWaiting);
    return Column(children: [
      const SizedBox(height: 4),
      SizedBox(
          height: 48,
          width: double.infinity,
          child: CustomPaint(
              painter: _VoiceWave(
                  List.of(_levels), theme.colorScheme.primary, cards.divider))),
      const SizedBox(height: 10),
      // Reserve the same height before and after recognition so the held
      // button does not move when text arrives or wraps.
      Container(
        height: scale.scale(11) * 1.5 + scale.scale(16) * 3.2 + 30,
        width: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: preview == null ? Colors.transparent : cards.soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: preview == null
            ? Text(waiting,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: theme.hintColor))
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                    Text(l10n.voiceRecordingPreview,
                        style: TextStyle(
                            fontSize: 11, height: 1.5, color: theme.hintColor)),
                    const SizedBox(height: 4),
                    Flexible(
                        child: SingleChildScrollView(
                      reverse: true,
                      child: Semantics(
                          liveRegion: true,
                          child: Text(preview,
                              style: TextStyle(
                                  fontSize: 16,
                                  height: 1.6,
                                  fontWeight: FontWeight.w500,
                                  color: theme.colorScheme.onSurface))),
                    )),
                  ]),
      ),
      const SizedBox(height: 13),
      Text(hint,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: theme.hintColor)),
    ]);
  }

  Widget _holdButton(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final label = _isHolding
        ? l10n.voiceRecordingReleaseButton
        : l10n.voiceRecordingHoldToTalk;
    void release(PointerEvent event) {
      if (event.pointer != _pointer) return;
      _pointer = null;
      _onHoldEnd(cancelled: event is PointerCancelEvent);
    }

    return Semantics(
        button: true,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (_pointer != null) return;
            _pointer = event.pointer;
            _onHoldStart();
          },
          onPointerUp: release,
          onPointerCancel: release,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
                color: scheme.primary, borderRadius: BorderRadius.circular(15)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.mic, size: 16, color: scheme.onPrimary),
              const SizedBox(width: 6),
              Flexible(
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: scheme.onPrimary))),
            ]),
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_isProcessing) {
      final taskId = _activeTaskId;
      final transcript = taskId == null
          ? null
          : ref.watch(aiTasksStreamProvider.select((tasks) => tasks.valueOrNull
              ?.where((item) =>
                  item.task.id == taskId &&
                  item.task.status == AiTaskStatus.running &&
                  item.task.stage != AiTaskStage.transcribing)
              .firstOrNull
              ?.task
              .rawText));
      return RecordingProgressDialog(
        saving: _saving,
        sourceLabel: l10n.voiceRecordingTitle,
        ledgerName: ref.watch(currentLedgerProvider).valueOrNull?.name,
        voice: true,
        voiceTranscript: transcript,
        onMoveToBackground: _activeTaskId == null
            ? null
            : () {
                _movedToBackground = true;
                final taskId = _activeTaskId!;
                ref.read(aiTaskQueueServiceProvider).detachWaiter(taskId);
                final reviewMode =
                    ref.read(smartBillingReviewBeforeSaveProvider);
                _popWithToast(
                  reviewMode
                      ? l10n.aiTaskToastQueuedReview
                      : l10n.aiTaskToastQueuedAuto,
                  tone: BeeTone.neutral,
                );
              },
      );
    }
    final error = _errorMessage != null;
    return PopScope<void>(
      onPopInvokedWithResult: (popped, _) {
        if (popped) _closeRecording();
      },
      child: BeeDialog(
        showClose: false,
        title: Row(children: [
          Expanded(child: Text(l10n.voiceRecordingTitle)),
          if (!error) _timerLabel(l10n),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_errorMessage != null) ...[
            BeeLineIcon(
              'CircleAlert',
              size: 36,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: BeeTokens.textPrimary(context),
              ),
            ),
            if (_recognizedText != null && _recognizedText!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildRecognizedTextBlock(),
            ],
          ] else if (_isRecording || _isHoldToTalk)
            _recordingContent(l10n)
          else
            Text(_status ?? l10n.voiceRecordingPreparing),
        ]),
        actions: [
          BeeButton(
            label: error ? l10n.commonClose : l10n.commonCancel,
            kind: BeeButtonKind.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          if (!error && _isHoldToTalk)
            Builder(builder: (context) => _holdButton(context, l10n))
          else if (!error && _isRecording)
            BeeButton(label: l10n.commonFinish, onPressed: _stopAndProcess),
          if (error && _activeTaskId != null)
            BeeButton(
              onPressed: () {
                final taskId = _activeTaskId;
                final nav = Navigator.of(context);
                nav.pop();
                if (!nav.mounted) return;
                nav.push(
                  MaterialPageRoute<void>(
                    builder: (_) => AiTaskCenterPage(
                      initialTab: AiTaskCenterTab.anomaly,
                      focusTaskId: taskId,
                    ),
                  ),
                );
              },
              label: l10n.aiTaskCenterTitle,
            ),
        ],
      ),
    );
  }
}

class _VoiceWave extends CustomPainter {
  const _VoiceWave(this.levels, this.primary, this.quiet);

  final List<double> levels;
  final Color primary, quiet;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width * .86 / levels.length;
    final pen = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = step * .5;
    for (var i = 0; i < levels.length; i++) {
      final x = size.width * .07 + step * (i + .5);
      final half = levels[i] * levels[i] * size.height * .45;
      pen.color = levels[i] < .1 ? quiet : primary;
      canvas.drawLine(Offset(x, size.height / 2 - half),
          Offset(x, size.height / 2 + half), pen);
    }
  }

  @override
  bool shouldRepaint(_VoiceWave oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.quiet != quiet ||
      oldDelegate.levels != levels;
}
