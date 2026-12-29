import 'dart:async';
import 'dart:convert';

import 'package:beecount_business_ui/annual_report.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../../services/export/share_poster_service.dart';
import 'annual_reminder.dart';
import 'bindings/annual_story_data.dart';
import 'bindings/annual_story_poster_qr.dart';

const annualStoryAsset = 'assets/year/player.html';

String annualStoryDocument(String template, Map<String, Object?> story) {
  final year = story['year'];
  if (year is! int ||
      story['schema'] != 1 ||
      story['source'] != 'app' ||
      !template.contains('id="story">@DATA@</script>')) {
    throw const FormatException('Invalid annual story');
  }
  return template
      .replaceAll('@YEAR@', '$year')
      .replaceAll('@LABEL@', 'App')
      .replaceFirst('@DATA@', base64Encode(utf8.encode(jsonEncode(story))));
}

// The only outbound data is a user-requested, fixed-size poster. No file,
// navigation, account, storage or ledger RPC is exposed to JavaScript.
Uint8List? annualStoryPoster(String message) {
  const prefix = 'data:image/png;base64,';
  if (!message.startsWith(prefix) || message.length > 16 * 1024 * 1024) {
    return null;
  }
  try {
    final bytes = base64Decode(message.substring(prefix.length));
    if (bytes.length < 33) return null;
    final data = ByteData.sublistView(bytes);
    if (data.getUint32(0) != 0x89504e47 ||
        data.getUint32(4) != 0x0d0a1a0a ||
        data.getUint32(8) != 13 ||
        data.getUint32(12) != 0x49484452 ||
        data.getUint32(16) != 1440 ||
        data.getUint32(20) != 1920) {
      return null;
    }
    return bytes;
  } on FormatException {
    return null;
  }
}

class AnnualStoryPage extends ConsumerStatefulWidget {
  const AnnualStoryPage(
      {super.key,
      required this.year,
      required this.ledgerId,
      this.invited = false});
  final bool invited;
  final int year;
  final int ledgerId;

  static bool get supported =>
      !kIsWeb &&
      const {TargetPlatform.android, TargetPlatform.iOS, TargetPlatform.macOS}
          .contains(defaultTargetPlatform);

  @override
  ConsumerState<AnnualStoryPage> createState() => _AnnualStoryPageState();
}

class _AnnualStoryPageState extends ConsumerState<AnnualStoryPage>
    with WidgetsBindingObserver {
  static const _background = Color(0xff02050c);
  WebViewController? _player;
  bool _ready = false;
  Timer? _timeout;
  AnnualReminder? _session;
  bool _empty = false, _failed = false, _covered = false, _sharing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _covered = state != null && state != AppLifecycleState.resumed;
    _session = ref.read(annualReminderProvider).valueOrNull;
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timeout?.cancel();
    _setActive(false);
    _player = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final covered = state != AppLifecycleState.resumed;
    if (covered == _covered) return;
    setState(() => _covered = covered);
    _setActive(!covered && ModalRoute.of(context)?.isCurrent == true);
  }

  void _setActive(bool active) {
    if (!_ready) return;
    final script = active
        ? 'window.setAnnualActive(true);'
        : "window.setAnnualActive(false); if (!secret) document.getElementById('hide').click();";
    unawaited(_player?.runJavaScript(script).catchError((_) {}));
  }

  void _fail() {
    _timeout?.cancel();
    if (mounted) {
      _setActive(false);
      setState(() {
        _ready = false;
        _player = null;
        _failed = true;
      });
    }
  }

  Future<void> _load() async {
    WebViewController? loading;
    try {
      final story = await loadAnnualStory(
          ref.read(databaseProvider), widget.ledgerId, widget.year,
          now: ref.read(annualClockProvider)());
      if (!mounted) return;
      if (story == null) {
        setState(() => _empty = true);
        return;
      }
      final template =
          await rootBundle.loadString(annualStoryAsset, cache: false);
      if (!mounted) return;
      final locale = Localizations.localeOf(context);
      story['invited'] = widget.invited;
      story['locale'] = locale.languageCode == 'zh'
          ? (locale.countryCode == 'TW' || locale.scriptCode == 'Hant'
              ? 'zh-TW'
              : 'zh-CN')
          : 'en';
      // Allow the offline soundtrack only in this navigation-locked player.
      final params = WebViewPlatform.instance is WebKitWebViewPlatform
          ? WebKitWebViewControllerCreationParams(
              mediaTypesRequiringUserAction: const {PlaybackMediaTypes.video})
          : const PlatformWebViewControllerCreationParams();
      final controller = WebViewController.fromPlatformCreationParams(params);
      if (defaultTargetPlatform != TargetPlatform.macOS) {
        await controller.setBackgroundColor(_background);
      }
      final platform = controller.platform;
      if (platform is AndroidWebViewController) {
        try {
          await platform.setMediaPlaybackRequiresUserGesture(false);
        } on PlatformException {
          // Some WebViews only allow audio after the first tap.
        }
      }
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) =>
            request.isMainFrame && request.url == 'about:blank'
                ? NavigationDecision.navigate
                : NavigationDecision.prevent,
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && _player == controller) _fail();
        },
      ));
      await controller.addJavaScriptChannel('YearPoster',
          onMessageReceived: (message) {
        if (!mounted || _player != controller) return;
        if (message.message == 'ready') {
          if (_ready) return;
          _timeout?.cancel();
          setState(() => _ready = true);
          final visible = !_covered &&
              ref.read(currentLedgerIdProvider) == widget.ledgerId &&
              ModalRoute.of(context)?.isCurrent == true;
          _setActive(visible);
          if (story['fullYear'] == true && visible) {
            unawaited(_markViewed());
          }
          return;
        }
        if (_ready && !_covered) _share(message.message);
      });
      if (!mounted || ref.read(currentLedgerIdProvider) != widget.ledgerId) {
        return;
      }
      loading = controller;
      setState(() => _player = controller);
      _timeout = Timer(const Duration(seconds: 15), _fail);
      await controller.loadHtmlString(annualStoryDocument(template, story));
    } catch (_) {
      // A timed-out load can finish after the user has already retried.
      if (loading == null || _player == loading) _fail();
    }
  }

  Future<void> _markViewed() async {
    final store = await ref.read(annualReminderProvider.future);
    if (mounted &&
        store != null &&
        (_session == null || store == _session) &&
        ref.read(currentLedgerIdProvider) == widget.ledgerId) {
      await store.change('view', widget.year);
    }
  }

  Future<void> _share(String message) async {
    if (_sharing ||
        _covered ||
        ModalRoute.of(context)?.isCurrent != true ||
        ref.read(currentLedgerIdProvider) != widget.ledgerId) {
      return;
    }
    final image = annualStoryPoster(message);
    if (image == null) return;
    _sharing = true;
    try {
      final stamped = await stampAnnualStoryPosterQr(image);
      if (!mounted ||
          _covered ||
          ModalRoute.of(context)?.isCurrent != true ||
          ref.read(currentLedgerIdProvider) != widget.ledgerId) {
        return;
      }
      await showDialog<void>(
        context: context,
        barrierColor: const Color(0xCC02040A),
        builder: (dialogContext) => _AnnualStoryPosterPreviewDialog(
          imageBytes: stamped,
        ),
      );
    } finally {
      _sharing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(annualReminderProvider).valueOrNull;
    _session ??= session;
    final ledger = _player == null ? null : ref.watch(currentLedgerProvider);
    final changed = ref.watch(currentLedgerIdProvider) != widget.ledgerId ||
        (ledger != null &&
            ledger.hasValue &&
            ledger.valueOrNull?.id != widget.ledgerId) ||
        session != _session;
    if (changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.maybePop(context);
        }
      });
    }
    return Scaffold(
        backgroundColor: _background,
        body: SafeArea(
            child: Column(children: [
          Row(children: [
            IconButton(
                tooltip: l.commonClose,
                icon: const BeeLineIcon('X', color: Colors.white),
                onPressed: () => Navigator.maybePop(context)),
            Expanded(
                child: Text(l.annualStoryTitle,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600))),
            Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Text('${widget.year}',
                    style: const TextStyle(color: Color(0xffffcf87)))),
          ]),
          Expanded(
              child: Stack(fit: StackFit.expand, children: [
            // Mount the platform view so it can paint. Keep the first native
            // frame and texture decode behind the same opaque loading layer.
            if (_player != null && !changed)
              ExcludeSemantics(
                  excluding: !_ready || _covered,
                  child: WebViewWidget(controller: _player!)),
            if (!_ready || changed)
              ColoredBox(
                  color: _background,
                  child: Center(
                      child: Padding(
                          padding: const EdgeInsets.all(24),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            Text(
                                changed || _failed
                                    ? l.annualInviteFailed
                                    : _empty
                                        ? l.annualReportNoData(widget.year)
                                        : l.annualInviteWait,
                                style: const TextStyle(color: Colors.white),
                                textAlign: TextAlign.center),
                            if (_failed && !changed)
                              TextButton(
                                  onPressed: () {
                                    setState(() => _failed = false);
                                    _load();
                                  },
                                  child: Text(l.annualInviteRetry)),
                          ])))),
            if (_covered) const ColoredBox(color: _background),
          ])),
        ])));
  }
}

class _AnnualStoryPosterPreviewDialog extends StatefulWidget {
  const _AnnualStoryPosterPreviewDialog({required this.imageBytes});
  final Uint8List imageBytes;

  @override
  State<_AnnualStoryPosterPreviewDialog> createState() =>
      _AnnualStoryPosterPreviewDialogState();
}

class _AnnualStoryPosterPreviewDialogState
    extends State<_AnnualStoryPosterPreviewDialog> {
  bool _busy = false;

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l = AppLocalizations.of(context);
    try {
      final result =
          await SharePosterService.savePosterToGallery(widget.imageBytes);
      if (!mounted) return;
      switch (result) {
        case SavePosterResult.success:
          showBeeToast(context, l.annualReportSaveSuccess,
              tone: BeeTone.success);
          Navigator.pop(context);
        case SavePosterResult.accessDenied:
          showBeeToast(context, l.sharePosterPermissionDenied,
              tone: BeeTone.warning);
        case SavePosterResult.failed:
          showBeeToast(context, l.sharePosterSaveFailed, tone: BeeTone.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share(Rect anchor) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l = AppLocalizations.of(context);
    try {
      await SharePosterService.sharePoster(
        widget.imageBytes,
        sharePositionOrigin: anchor,
        onError: (_) {
          if (mounted) {
            showBeeToast(context, l.commonFailed, tone: BeeTone.error);
          }
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Theme(
      data: beeTheme(
        brightness: Brightness.dark,
        accent: const Color(0xffffcf87),
      ),
      child: BeeAnnualPosterPreview(
        title: l.annualStoryTitle,
        closeLabel: l.commonClose,
        saveLabel: l.sharePosterSave,
        shareLabel: l.sharePosterShare,
        preview: Image.memory(widget.imageBytes, fit: BoxFit.contain),
        busy: _busy,
        surfaceColor: const Color(0xff080d1a),
        canvasColor: const Color(0xff03060e),
        onSave: _save,
        onShare: null,
        onShareAnchored: _share,
        onClose: () => Navigator.pop(context),
      ),
    );
  }
}
