import 'dart:async';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../branding/bee_artwork.dart';

/// The operation owns its notifier. Only real extraction/persistence events
/// change the stage; elapsed time adds a hint, never a made-up progress value.
class RecordingProgressDialog extends StatefulWidget {
  const RecordingProgressDialog({
    super.key,
    required this.saving,
    required this.sourceLabel,
    this.ledgerName,
    this.voice = false,
    this.voiceTranscript,
    this.onMoveToBackground,
    this.backgroundActionDelay = const Duration(seconds: 5),
  });
  final ValueListenable<bool> saving;
  final String sourceLabel;
  final String? ledgerName;
  final bool voice;
  final String? voiceTranscript;

  /// 前台识别等待超过 [backgroundActionDelay] 后允许用户点「转入后台继续」。
  final VoidCallback? onMoveToBackground;
  final Duration backgroundActionDelay;

  @override
  State<RecordingProgressDialog> createState() =>
      _RecordingProgressDialogState();
}

class _RecordingProgressDialogState extends State<RecordingProgressDialog> {
  Timer? _slowTimer;
  Timer? _bgTimer;
  late final DateTime _createdAt;
  bool _slow = false;
  bool _showBackgroundAction = false;

  @override
  void initState() {
    super.initState();
    _createdAt = DateTime.now();
    _slowTimer = Timer(const Duration(seconds: 12), () {
      if (mounted) setState(() => _slow = true);
    });
    _syncBackgroundTimer();
  }

  @override
  void didUpdateWidget(covariant RecordingProgressDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.onMoveToBackground == null) !=
            (widget.onMoveToBackground == null) ||
        oldWidget.backgroundActionDelay != widget.backgroundActionDelay) {
      _syncBackgroundTimer();
    }
  }

  void _syncBackgroundTimer() {
    _bgTimer?.cancel();
    _bgTimer = null;
    if (widget.onMoveToBackground == null) {
      if (_showBackgroundAction) {
        _showBackgroundAction = false;
      }
      return;
    }
    if (_showBackgroundAction) return;
    final elapsed = DateTime.now().difference(_createdAt);
    final remaining = widget.backgroundActionDelay - elapsed;
    if (remaining <= Duration.zero) {
      _showBackgroundAction = true;
      return;
    }
    _bgTimer = Timer(remaining, () {
      if (mounted) setState(() => _showBackgroundAction = true);
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _bgTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final transcript = widget.voiceTranscript?.trim();
    final detail = !widget.voice
        ? l.recordingProgressRecognizingDetail
        : transcript == null || transcript.isEmpty
            ? l.aiTaskStageTranscribing
            : l.aiTaskEditorBannerVoice(transcript);
    return PopScope(
        canPop: false,
        child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
            child: SingleChildScrollView(
                child: ValueListenableBuilder<bool>(
                    valueListenable: widget.saving,
                    builder: (context, saving, _) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RecordingProgressCard(
                              title: saving
                                  ? l.recordingProgressSaving
                                  : l.recordingProgressRecognizing,
                              description: saving
                                  ? l.recordingProgressSavingDetail
                                  : detail,
                              descriptionMaxLines: widget.voice ? 4 : null,
                              contextLabel: [
                                widget.sourceLabel,
                                if (widget.ledgerName?.isNotEmpty == true)
                                  widget.ledgerName!
                              ].join(' · '),
                              contextIcon: BeeLineIcon(
                                  widget.voice ? 'Mic' : 'Image',
                                  size: 12),
                              mark: BeeIcon(
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 40),
                              waitHint: _slow ? l.recordingProgressSlow : null,
                            ),
                            if (!saving &&
                                _showBackgroundAction &&
                                widget.onMoveToBackground != null) ...[
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 310),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: BeeButton(
                                    label: l.aiTaskActionMoveToBackground,
                                    icon: const BeeLineIcon('Clock', size: 15),
                                    kind: BeeButtonKind.secondary,
                                    onPressed: widget.onMoveToBackground,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        )))));
  }
}
