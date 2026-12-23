import 'dart:async';

import 'package:beecount_ui/beecount_ui.dart';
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
  const OnDeviceModelPage({super.key})
      : base = null,
        projector = null,
        speech = null,
        sources = null;

  /// 仅供测试：换入可控的模型包和下载源存储。
  @visibleForTesting
  const OnDeviceModelPage.forTesting({
    super.key,
    required this.base,
    required this.projector,
    required this.speech,
    required this.sources,
  });

  final OnDeviceModel? base, projector, speech;
  final ModelDownloadSourceStore? sources;

  @override
  State<OnDeviceModelPage> createState() => _OnDeviceModelPageState();
}

class _OnDeviceModelPageState extends State<OnDeviceModelPage> {
  late final _base = widget.base ?? OnDeviceModel.shared;
  late final _projector = widget.projector ?? OnDeviceModel.visionProjector;
  late final _speech = widget.speech ?? OnDeviceModel.speechModel;
  late final _sources = widget.sources ?? OnDeviceModel.downloadSources;
  late final _packages =
      Listenable.merge([_base, _projector, _speech, _sources]);
  OnDeviceModel? _testing;
  OnDeviceModel? _removing;
  final _testResults = <OnDeviceModel, String>{};

  bool get _busy => _testing != null || _removing != null;

  @override
  void initState() {
    super.initState();
    unawaited(_sources.load());
    _base.refresh();
    _projector.refresh();
    _speech.refresh();
  }

  Future<void> _test(OnDeviceModel model, AICapabilityType type) async {
    final l = AppLocalizations.of(context);
    setState(() {
      _testing = model;
      _testResults.remove(model);
    });
    String message;
    try {
      switch (type) {
        case AICapabilityType.text:
          await OnDeviceText.shared.test();
          message = l.aiOnDeviceTestPassed;
        case AICapabilityType.vision:
          await OnDeviceVision.shared.test();
          message = l.aiOnDeviceVisionTestPassed;
        case AICapabilityType.speech:
          message =
              l.aiOnDeviceSpeechTestPassed(await OnDeviceModel.testSpeech());
      }
    } on LocalInferenceError catch (error) {
      message =
          AIProviderFactory.localInferenceMessage(l, error, capability: type);
    } catch (_) {
      message = l.aiOnDeviceFailed;
    }
    if (!mounted) return;
    setState(() {
      _testing = null;
      _testResults[model] = message;
    });
  }

  Future<void> _remove(
      OnDeviceModel model, AICapabilityType type, String label) async {
    final l = AppLocalizations.of(context);
    final detail = switch (type) {
      AICapabilityType.text => _projector.supported
          ? l.aiOnDeviceBaseRemoveConfirm
          : l.aiOnDeviceRemoveConfirm,
      AICapabilityType.vision => l.aiOnDeviceVisionRemoveConfirm,
      AICapabilityType.speech => l.aiOnDeviceSpeechRemoveConfirm,
    };
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialog) => BeeDialog(
        title: Text(label),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.commonCancel),
          ),
          BeeButton(
            label: label,
            kind: BeeButtonKind.danger,
            onPressed: () => Navigator.pop(dialog, true),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() {
      _removing = model;
      _testResults.remove(model);
      if (type == AICapabilityType.text) _testResults.remove(_projector);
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
          BeePageHeader(
              title: l.aiOnDeviceProvider, leading: const BackButton()),
          Expanded(
            child: ListenableBuilder(
              listenable: _packages,
              builder: (context, _) => BeePageBody(children: [
                _packageCard(context, _base, AICapabilityType.text),
                if (_base.supported)
                  Text(
                    _base.phase == OnDeviceModelPhase.ready
                        ? l.aiOnDeviceChooseHint
                        : l.aiOnDeviceDownloadHint,
                    style: hintStyle,
                  ),
                if (_projector.supported) ...[
                  _packageCard(context, _projector, AICapabilityType.vision),
                  Text(
                    _base.phase != OnDeviceModelPhase.ready
                        ? l.aiOnDeviceVisionNeedsBase
                        : l.aiOnDeviceVisionChooseHint,
                    style: hintStyle,
                  ),
                ],
                if (_speech.supported) ...[
                  _packageCard(context, _speech, AICapabilityType.speech),
                  Text(l.aiOnDeviceSpeechChooseHint, style: hintStyle),
                ],
                if (_base.supported) _sourceRow(context),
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
    showDialog<void>(
      context: context,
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
      ),
    );
  }

  Widget _packageCard(
      BuildContext context, OnDeviceModel model, AICapabilityType type) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final baseNeeded = type == AICapabilityType.vision &&
        _base.phase != OnDeviceModelPhase.ready;
    final (icon, title, size, downloadLabel, testLabel, removeLabel) =
        switch (type) {
      AICapabilityType.text => (
          'Smartphone',
          OnDeviceModel.displayName,
          _projector.supported
              ? l.aiOnDeviceBaseSize(OnDeviceModel.displaySize)
              : l.aiOnDeviceModelSize(OnDeviceModel.displaySize),
          l.aiOnDeviceDownload,
          l.aiOnDeviceTest,
          l.aiOnDeviceRemove,
        ),
      AICapabilityType.vision => (
          'Images',
          l.aiOnDeviceVisionTitle,
          l.aiOnDeviceVisionSize(OnDeviceModel.visionDisplaySize),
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
          Row(children: [
            Expanded(
              child: Text(phase.label(l), style: theme.textTheme.bodyMedium),
            ),
            if (!ready && !verifying && model.progress > 0)
              Text('${(model.progress * 100).floor()}%'),
          ]),
          if (downloading || verifying) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: verifying ? null : model.progress,
              semanticsLabel: phase.label(l),
            ),
          ],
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
                    onPressed:
                        _busy || baseNeeded ? null : () => _test(model, type),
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
          if (_testResults[model] case final String result
              when ready && !baseNeeded) ...[
            const SizedBox(height: 12),
            Semantics(liveRegion: true, child: Text(result)),
          ],
        ],
      ),
    );
  }
}
