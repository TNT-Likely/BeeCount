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

class OnDeviceModelPage extends StatefulWidget {
  const OnDeviceModelPage({super.key});

  @override
  State<OnDeviceModelPage> createState() => _OnDeviceModelPageState();
}

class _OnDeviceModelPageState extends State<OnDeviceModelPage> {
  final _base = OnDeviceModel.shared;
  final _projector = OnDeviceModel.visionProjector;
  final _speech = OnDeviceModel.speechModel;
  late final _packages = Listenable.merge([_base, _projector, _speech]);
  OnDeviceModel? _testing;
  OnDeviceModel? _removing;
  final _testResults = <OnDeviceModel, String>{};

  bool get _busy => _testing != null || _removing != null;

  @override
  void initState() {
    super.initState();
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
              ]),
            ),
          ),
        ],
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
