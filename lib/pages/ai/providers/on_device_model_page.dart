import 'dart:async';
import 'dart:typed_data';

import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';

import '../../../ai/local/on_device_model.dart';
import '../../../ai/local/on_device_text.dart';
import '../../../ai/local/on_device_vision.dart';
import '../../../ai/providers/ai_provider_config.dart';
import '../../../ai/providers/ai_provider_factory.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/scaffold/widgets/page_scaffold.dart';

extension OnDeviceModelPhaseLabel on OnDeviceModelPhase {
  String label(AppLocalizations l) => switch (this) {
        OnDeviceModelPhase.unavailable => l.aiOnDeviceUnsupported,
        OnDeviceModelPhase.missing => l.aiOnDevicePending,
        OnDeviceModelPhase.downloading => l.aiOnDeviceDownloading,
        OnDeviceModelPhase.paused => l.aiOnDevicePaused,
        OnDeviceModelPhase.verifying => l.aiOnDeviceVerifying,
        OnDeviceModelPhase.ready => l.aiOnDeviceReady,
        OnDeviceModelPhase.networkError => l.aiOnDeviceDownloadFailed,
        OnDeviceModelPhase.integrityError => l.aiOnDeviceIntegrityFailed,
        OnDeviceModelPhase.storageError => l.aiOnDeviceStorageFailed,
      };
}

extension on ModelDownloadFamily {
  String label(AppLocalizations l) => switch (this) {
        ModelDownloadFamily.huggingFace => l.aiOnDeviceSourceHuggingFace,
        ModelDownloadFamily.modelScope => l.aiOnDeviceSourceModelScope,
      };
}

extension on ModelDownloadSource {
  String label(AppLocalizations l) => switch (this) {
        ModelDownloadSource.automatic => l.aiOnDeviceSourceAutomatic,
        ModelDownloadSource.modelScope => l.aiOnDeviceSourceModelScope,
        ModelDownloadSource.huggingFace => l.aiOnDeviceSourceHuggingFace,
      };

  String hint(AppLocalizations l) => switch (this) {
        ModelDownloadSource.automatic => l.aiOnDeviceSourceAutomaticHint,
        ModelDownloadSource.modelScope => l.aiOnDeviceSourceModelScopeHint,
        ModelDownloadSource.huggingFace => l.aiOnDeviceSourceHuggingFaceHint,
      };
}

class OnDeviceModelPage extends StatefulWidget {
  const OnDeviceModelPage({super.key, this.base})
      : projector = null,
        speech = null,
        sources = null,
        testText = null,
        testVision = null,
        testSpeech = null;

  /// 仅供测试：换入可控的模型包、下载源存储与自检执行器。
  @visibleForTesting
  const OnDeviceModelPage.forTesting({
    super.key,
    required this.base,
    required this.projector,
    required this.speech,
    required this.sources,
    this.testText,
    this.testVision,
    this.testSpeech,
  });

  final OnDeviceModel? base, projector, speech;
  final ModelDownloadSourceStore? sources;
  final Future<OnDeviceTextTestResult> Function()? testText;
  final Future<OnDeviceVisionTestResult> Function({
    void Function(Uint8List pngBytes, int colorValue, String expected)?
        onSamplePrepared,
  })? testVision;
  final Future<OnDeviceSpeechTestResult> Function()? testSpeech;

  @override
  State<OnDeviceModelPage> createState() => _OnDeviceModelPageState();
}

class _ModelTestDisplay {
  const _ModelTestDisplay({
    required this.type,
    required this.passed,
    required this.inputLabel,
    required this.outputText,
    this.expectedHint,
    this.imageBytes,
    this.imageFallbackColor,
    this.elapsedMs,
  });

  final AICapabilityType type;
  final bool passed;
  final String inputLabel;
  final String outputText;
  final String? expectedHint;
  final Uint8List? imageBytes;
  final int? imageFallbackColor;
  final int? elapsedMs;
}

class _OnDeviceModelPageState extends State<OnDeviceModelPage> {
  late final _bases =
      widget.base == null ? OnDeviceModel.models : [widget.base!];
  OnDeviceModel? _projectorFor(OnDeviceModel base) =>
      widget.projector ?? base.projector;
  late final _speech = widget.speech ?? OnDeviceModel.speechModel;
  late final _sources = widget.sources ?? OnDeviceModel.downloadSources;
  late final _packages = Listenable.merge([
    for (final base in _bases) ...[base, _projectorFor(base)],
    _speech,
    _sources,
  ]);
  OnDeviceModel? _testing;
  OnDeviceModel? _removing;
  final _testResults = <OnDeviceModel, _ModelTestDisplay>{};

  bool get _busy => _testing != null || _removing != null;

  @override
  void initState() {
    super.initState();
    unawaited(_sources.load());
    for (final base in _bases) {
      unawaited(base.refresh());
      unawaited(_projectorFor(base)?.refresh());
    }
    _speech.refresh();
  }

  Future<void> _test(
      OnDeviceModel model, AICapabilityType type, OnDeviceModel? base) async {
    final l = AppLocalizations.of(context);
    setState(() {
      _testing = model;
      _testResults.remove(model);
    });
    Uint8List? visionSampleBytes;
    int? visionSampleColor;
    String? visionExpected;
    String defaultInputLabel() => switch (type) {
          AICapabilityType.chat ||
          AICapabilityType.text =>
            OnDeviceText.testPrompt,
          AICapabilityType.vision => OnDeviceVision.testPrompt,
          AICapabilityType.speech =>
            l.aiOnDeviceSpeechTestInput(OnDeviceModel.speechSampleDisplayName),
        };
    _ModelTestDisplay display;
    try {
      switch (type) {
        case AICapabilityType.chat:
        case AICapabilityType.text:
          final res = await (widget.testText?.call() ??
              OnDeviceText(model.generate).test());
          display = _ModelTestDisplay(
            type: type,
            passed: true,
            inputLabel: res.prompt,
            outputText: res.output,
            elapsedMs: res.elapsedMs,
          );
        case AICapabilityType.vision:
          void onPrepared(Uint8List pngBytes, int colorValue, String expected) {
            visionSampleBytes = pngBytes;
            visionSampleColor = colorValue;
            visionExpected = expected;
          }
          final res = await (widget.testVision != null
              ? widget.testVision!(onSamplePrepared: onPrepared)
              : OnDeviceVision.forModel(base!)
                  .test(onSamplePrepared: onPrepared));
          display = _ModelTestDisplay(
            type: type,
            passed: true,
            inputLabel: res.prompt,
            outputText: res.output,
            expectedHint: l.aiOnDeviceTestExpectedHint(res.expected),
            imageBytes: res.imageBytes,
            imageFallbackColor: res.colorValue,
            elapsedMs: res.elapsedMs,
          );
        case AICapabilityType.speech:
          final res = await (widget.testSpeech?.call() ??
              OnDeviceModel.testSpeechDetailed());
          final sampleInfo = res.durationSeconds != null
              ? '${res.sampleName} · ${res.durationSeconds!.toStringAsFixed(1)}s'
              : res.sampleName;
          display = _ModelTestDisplay(
            type: type,
            passed: true,
            inputLabel: l.aiOnDeviceSpeechTestInput(sampleInfo),
            outputText: res.transcript,
            elapsedMs: res.elapsedMs,
          );
      }
    } on LocalInferenceError catch (error) {
      display = _ModelTestDisplay(
        type: type,
        passed: false,
        inputLabel: defaultInputLabel(),
        outputText:
            AIProviderFactory.localInferenceMessage(l, error, capability: type),
        expectedHint: visionExpected != null
            ? l.aiOnDeviceTestExpectedHint(visionExpected!)
            : null,
        imageBytes: visionSampleBytes,
        imageFallbackColor: visionSampleColor,
      );
    } catch (_) {
      display = _ModelTestDisplay(
        type: type,
        passed: false,
        inputLabel: defaultInputLabel(),
        outputText: l.aiOnDeviceFailed,
        expectedHint: visionExpected != null
            ? l.aiOnDeviceTestExpectedHint(visionExpected!)
            : null,
        imageBytes: visionSampleBytes,
        imageFallbackColor: visionSampleColor,
      );
    }
    if (!mounted) return;
    setState(() {
      _testing = null;
      _testResults[model] = display;
    });
  }

  Future<void> _remove(
      OnDeviceModel model, AICapabilityType type, String label) async {
    final l = AppLocalizations.of(context);
    final detail = switch (type) {
      AICapabilityType.chat ||
      AICapabilityType.text =>
        _projectorFor(model)?.supported == true
            ? l.aiOnDeviceBaseRemoveConfirm
            : l.aiOnDeviceRemoveConfirm,
      AICapabilityType.vision => l.aiOnDeviceVisionRemoveConfirm,
      AICapabilityType.speech => l.aiOnDeviceSpeechRemoveConfirm,
    };
    final confirm = await showBeeDialogRoute<bool>(context,
        builder: (dialog) => BeeDialog(
              title: Text(label),
              content: Text(detail),
              actions: [
                BeeButton(
                    label: l.commonCancel,
                    kind: BeeButtonKind.secondary,
                    onPressed: () => Navigator.pop(dialog, false)),
                BeeButton(
                  label: label,
                  kind: BeeButtonKind.danger,
                  onPressed: () => Navigator.pop(dialog, true),
                ),
              ],
            ));
    if (confirm != true || !mounted) return;
    setState(() {
      _removing = model;
      _testResults.remove(model);
      if (type == AICapabilityType.text) {
        _testResults.remove(_projectorFor(model));
      }
    });
    try {
      await model.remove();
    } finally {
      if (mounted) setState(() => _removing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hintStyle = Theme.of(context).textTheme.bodySmall;
    return V4PageScaffold(
      body: Column(
        children: [
          BeePageHeader(title: l.aiOnDeviceProvider, showBack: true),
          Expanded(
            child: ListenableBuilder(
              listenable: _packages,
              builder: (context, _) => BeePageBody(children: [
                for (final base in _bases) ...[
                  _packageCard(context, base, AICapabilityType.text),
                  if (base.supported)
                    Text(
                      base.phase == OnDeviceModelPhase.ready
                          ? l.aiOnDeviceChooseHint
                          : l.aiOnDeviceDownloadHint,
                      style: hintStyle,
                    ),
                  if (_projectorFor(base) case final projector?
                      when projector.supported) ...[
                    _packageCard(context, projector, AICapabilityType.vision,
                        base: base),
                    Text(
                      base.phase != OnDeviceModelPhase.ready
                          ? l.aiOnDeviceVisionNeedsBase
                          : l.aiOnDeviceVisionChooseHint,
                      style: hintStyle,
                    ),
                  ],
                ],
                if (_speech.supported) ...[
                  _packageCard(context, _speech, AICapabilityType.speech),
                  Text(l.aiOnDeviceSpeechChooseHint, style: hintStyle),
                ],
                if (_bases.first.supported) _sourceRow(context),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceRow(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BeeSurface(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: BeeMenuRow(
        title: l.aiOnDeviceSourceTitle,
        subtitle: l.aiOnDeviceSourceRow(_sources.choice.label(l)),
        leading: const BeeLineIcon('Globe'),
        onTap: () => _chooseSource(context),
      ),
    );
  }

  void _chooseSource(BuildContext context) {
    final l = AppLocalizations.of(context);
    showBeeDialogRoute<void>(context,
        builder: (dialog) => BeeDialog(
              title: Text(l.aiOnDeviceSourceTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final source in ModelDownloadSource.values)
                    BeeMenuRow(
                      title: source.label(l),
                      subtitle: source.hint(l),
                      selected: source == _sources.choice,
                      leading: BeeLineIcon(
                          source == _sources.choice ? 'CircleCheck' : 'Circle',
                          size: 20),
                      // 菜单行默认带箭头，这里只在当前项上打勾。
                      trailing: source == _sources.choice
                          ? const BeeLineIcon('Check', size: 18)
                          : const SizedBox.shrink(),
                      onTap: () {
                        Navigator.pop(dialog);
                        unawaited(_sources.select(source));
                      },
                    ),
                ],
              ),
            ));
  }

  Widget _packageCard(
      BuildContext context, OnDeviceModel model, AICapabilityType type,
      {OnDeviceModel? base}) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final baseNeeded = base != null && base.phase != OnDeviceModelPhase.ready;
    final (icon, title, size, downloadLabel, testLabel, removeLabel) =
        switch (type) {
      AICapabilityType.chat || AICapabilityType.text => (
          'Smartphone',
          model.name,
          _projectorFor(model)?.supported == true
              ? l.aiOnDeviceBaseSize(model.sizeLabel)
              : l.aiOnDeviceModelSize(model.sizeLabel),
          l.aiOnDeviceDownload,
          l.aiOnDeviceTest,
          l.aiOnDeviceRemove,
        ),
      AICapabilityType.vision => (
          'Images',
          _bases.length > 1
              ? '${base!.name} · ${l.aiOnDeviceVisionTitle}'
              : l.aiOnDeviceVisionTitle,
          l.aiOnDeviceVisionSize(model.sizeLabel),
          l.aiOnDeviceVisionDownload,
          l.aiOnDeviceVisionTest,
          l.aiOnDeviceVisionRemove,
        ),
      AICapabilityType.speech => (
          'Mic',
          OnDeviceModel.speechDisplayName,
          l.aiOnDeviceSpeechSize(OnDeviceModel.speechDisplaySize),
          l.aiOnDeviceSpeechDownload,
          l.aiOnDeviceSpeechTest,
          l.aiOnDeviceSpeechRemove,
        ),
    };
    final phase = model.phase;
    final ready = phase == OnDeviceModelPhase.ready;
    final downloading = phase == OnDeviceModelPhase.downloading;
    final verifying = phase == OnDeviceModelPhase.verifying;
    // 只在下载时说明连的是哪个站点，连上之前先说正在连接。
    final site = downloading ? model.activeSource : null;
    return BeeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            BeeLineIcon(icon, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Text(size, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          if (downloading || verifying)
            BeeProgress(
              value: verifying ? null : model.progress,
              label: phase.label(l),
              trailing: !verifying && model.progress > 0
                  ? '${(model.progress * 100).floor()}%'
                  : null,
              semanticsLabel: phase.label(l),
            )
          else
            Row(children: [
              Expanded(
                child: Text(phase.label(l), style: theme.textTheme.bodyMedium),
              ),
              if (!ready && model.progress > 0)
                Text('${(model.progress * 100).floor()}%'),
            ]),
          if (site != null) ...[
            const SizedBox(height: 8),
            Text(
              model.connecting
                  ? l.aiOnDeviceConnectingSource(site.label(l))
                  : l.aiOnDeviceDownloadSource(site.label(l)),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (model.supported) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (ready)
                  BeeButton(
                    label: testLabel,
                    loading: _testing == model,
                    onPressed: _busy || baseNeeded
                        ? null
                        : () => _test(model, type, base),
                  )
                else if (downloading)
                  BeeButton(
                    label: l.aiOnDevicePause,
                    kind: BeeButtonKind.secondary,
                    onPressed: model.pause,
                  )
                else if (!verifying)
                  BeeButton(
                    label:
                        model.progress > 0 ? l.aiOnDeviceResume : downloadLabel,
                    onPressed: _busy || baseNeeded
                        ? null
                        : () {
                            setState(() => _testResults.remove(model));
                            model.download();
                          },
                  ),
                if (ready || (!downloading && !verifying && model.progress > 0))
                  BeeButton(
                    label: removeLabel,
                    kind: BeeButtonKind.danger,
                    loading: _removing == model,
                    onPressed:
                        _busy ? null : () => _remove(model, type, removeLabel),
                  ),
              ],
            ),
          ],
          if (_testResults[model] case final _ModelTestDisplay result
              when ready && !baseNeeded) ...[
            const SizedBox(height: 12),
            _buildTestResultCard(context, result),
          ],
        ],
      ),
    );
  }

  Widget _buildTestResultCard(
      BuildContext context, _ModelTestDisplay result) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final sectionLabelStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: theme.hintColor,
    );
    final elapsedText = result.elapsedMs == null
        ? null
        : result.elapsedMs! >= 1000
            ? '${(result.elapsedMs! / 1000).toStringAsFixed(1)}s'
            : '${result.elapsedMs}ms';

    Widget inputContent;
    if (result.type == AICapabilityType.vision) {
      final hasPng = result.imageBytes != null && result.imageBytes!.isNotEmpty;
      final preview = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: result.imageFallbackColor != null
              ? Color(result.imageFallbackColor!)
              : cards.surface,
          border: Border.all(color: theme.dividerColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: hasPng
            ? Image.memory(
                result.imageBytes!,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              )
            : null,
      );
      inputContent = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          preview,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.aiOnDeviceVisionTestImageLabel,
                  style: TextStyle(fontSize: 11, color: theme.hintColor),
                ),
                const SizedBox(height: 2),
                Text(
                  result.inputLabel,
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (result.type == AICapabilityType.speech) {
      inputContent = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: BeeLineIcon('Mic', size: 15, color: theme.hintColor),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              result.inputLabel,
              style: const TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      );
    } else {
      inputContent = Text(
        result.inputLabel,
        style: const TextStyle(fontSize: 12.5, height: 1.4),
      );
    }

    return Semantics(
      liveRegion: true,
      child: Container(
        key: ValueKey('on-device-test-result-${result.type.name}'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cards.soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                BeeStatusPill(
                  label: result.passed
                      ? l.aiOnDeviceTestStatusPassed
                      : l.aiOnDeviceTestStatusFailed,
                  tone: result.passed ? BeeTone.success : BeeTone.error,
                ),
                const Spacer(),
                if (elapsedText != null)
                  Text(
                    elapsedText,
                    style: TextStyle(fontSize: 11.5, color: theme.hintColor),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(l.aiOnDeviceTestInputLabel, style: sectionLabelStyle),
            const SizedBox(height: 4),
            inputContent,
            const SizedBox(height: 10),
            Divider(height: 1, thickness: 0.6, color: theme.dividerColor),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.aiOnDeviceTestOutputLabel, style: sectionLabelStyle),
                if (result.expectedHint != null)
                  Text(
                    result.expectedHint!,
                    style: TextStyle(fontSize: 11, color: theme.hintColor),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              result.outputText,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                fontFamily: result.passed &&
                        result.type == AICapabilityType.text
                    ? 'monospace'
                    : null,
                color: result.passed
                    ? theme.colorScheme.onSurface
                    : beeToneColor(context, BeeTone.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
