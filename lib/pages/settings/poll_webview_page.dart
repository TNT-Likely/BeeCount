import 'dart:async';
import 'dart:convert';
import 'package:beecount_business_ui/support.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/theme_providers.dart';
import '../../providers/voxpop_poll_providers.dart';
import '../../services/polls/voxpop_poll_service.dart';
import '../../skins/premium_skins.dart';
import '../../styles/header_skins.dart';
import '../../styles/tokens.dart';
import 'support/bindings/support_frame.dart';
import 'support/bindings/support_platform.dart';

/// 从「我的」或首页打开投票入口：
/// - 只有 1 份进行中投票 → 直接打开内嵌投票 WebView
/// - 同时存在 ≥2 份进行中投票 → 弹出底部列表选择后再进入对应投票
Future<void> openVoxPopPollEntry(
  BuildContext context,
  WidgetRef ref,
  List<VoxPopPoll> polls,
) async {
  if (polls.isEmpty) return;
  if (polls.length == 1) {
    await openVoxPopPollPage(context, polls.first);
    return;
  }
  final l10n = AppLocalizations.of(context);
  final pollState = ref.read(voxPopPollStateProvider);
  final picked = await showBeeSheet<VoxPopPoll>(
    context,
    title: l10n.pollSheetTitle(polls.length),
    child: Builder(
      builder: (sheetContext) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final poll in polls)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  key: ValueKey('poll-sheet-item-${poll.id}'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.of(sheetContext).pop(poll),
                  child: BeeSurface(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                poll.title,
                                style: BeeTextTokens.strongTitle(sheetContext),
                              ),
                              if (poll.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  poll.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: BeeTextTokens.label(sheetContext),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                formatPollDeadlineLabel(sheetContext, poll),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Theme.of(sheetContext).hintColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        BeeStatusPill(
                          label: pollState.isVoted(poll.id)
                              ? l10n.pollBadgeVoted
                              : l10n.pollBadgePending,
                          tone: pollState.isVoted(poll.id)
                              ? BeeTone.success
                              : BeeTone.warning,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
  if (picked != null && context.mounted) {
    await openVoxPopPollPage(context, picked);
  }
}

Future<void> openVoxPopPollPage(BuildContext context, VoxPopPoll poll) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(builder: (_) => PollWebViewPage(poll: poll)),
  );
}

String formatPollDeadlineLabel(BuildContext context, VoxPopPoll poll) {
  final l10n = AppLocalizations.of(context);
  final closeAt = poll.closeAt;
  if (closeAt == null) return l10n.pollMetaLongTerm;
  final date = DateTime.fromMillisecondsSinceEpoch(closeAt * 1000, isUtc: true);
  final formatted = DateFormat.yMMMd(l10n.localeName).format(date);
  return l10n.pollMetaDeadline(formatted);
}

/// 应用内投票 WebView（加载 VoxPop `/embed/:id?chrome=app`）。
///
/// - 跟随 App 深浅模式与主题色；
/// - 放行 VoxPop 同源与 Cloudflare Turnstile 验证域名，其余外链转系统浏览器；
/// - 通过 `BeePollBridge` 接收提交回执事件，自动标记本机已参与；
/// - 右上角提供外部浏览器兜底入口。
class PollWebViewPage extends ConsumerStatefulWidget {
  const PollWebViewPage({super.key, required this.poll});

  final VoxPopPoll poll;

  static bool _isLocalTestHost(String host) =>
      host == 'localhost' || host == '127.0.0.1';

  /// 校验内嵌投票 WebView 的导航目标是否在允许的白名单内。
  ///
  /// - 放行 `about:` 无 host 内部跳转（如 `about:blank`，供内嵌页/Turnstile iframe 使用）；
  /// - 若 `initialUri` 本身是本地调试/QA 地址（`http://localhost` / `http://127.0.0.1`），
  ///   允许同 scheme+host 导航；
  /// - 其余导航必须使用 `https`，且 host 为 `initialHost`、`beejz.com`、
  ///   `*.beejz.com` 或 `challenges.cloudflare.com`（Cloudflare Turnstile 人机校验）。
  @visibleForTesting
  static bool isAllowedNavigation(Uri? target, Uri? initialUri) {
    if (target == null) return false;
    final scheme = target.scheme.toLowerCase();
    final host = target.host.toLowerCase();
    if (scheme == 'about' && host.isEmpty) return true;
    if (host.isEmpty) return false;

    final initialScheme = initialUri?.scheme.toLowerCase() ?? '';
    final initialHost = initialUri?.host.toLowerCase() ?? '';

    // 兼容本地调试 / 隔离 QA 使用 http://localhost 或 http://127.0.0.1
    if (scheme == 'http' &&
        initialScheme == 'http' &&
        _isLocalTestHost(initialHost) &&
        host == initialHost) {
      return true;
    }

    if (scheme != 'https') return false;
    if (initialScheme == 'https' &&
        initialHost.isNotEmpty &&
        host == initialHost) {
      return true;
    }
    if (host == 'beejz.com' ||
        (host.endsWith('.beejz.com') &&
            host.length > '.beejz.com'.length &&
            !host.startsWith('.'))) {
      return true;
    }
    // 允许 Cloudflare Turnstile 人机校验域在内嵌页正常加载
    if (host == 'challenges.cloudflare.com') return true;
    return false;
  }

  /// 外链转交系统浏览器前校验协议，仅放行安全的外部 URI（`https`/`http`/`mailto`）。
  @visibleForTesting
  static bool isSafeExternalUri(Uri? uri) {
    if (uri == null) return false;
    final scheme = uri.scheme.toLowerCase();
    if (scheme == 'https' || scheme == 'http') {
      return uri.host.isNotEmpty;
    }
    if (scheme == 'mailto') {
      return uri.path.isNotEmpty;
    }
    return false;
  }

  @override
  ConsumerState<PollWebViewPage> createState() => _PollWebViewPageState();
}

class _PollWebViewPageState extends ConsumerState<PollWebViewPage> {
  WebViewController? _controller;
  Uri? _embedUri;
  int _progress = 0;
  bool _failed = false;

  static String _hex(Color c) => [c.r, c.g, c.b]
      .map((v) => ((v * 255).round() & 0xff).toRadixString(16).padLeft(2, '0'))
      .join();

  void _handleBridgeMessage(JavaScriptMessage message) {
    try {
      final decoded = jsonDecode(message.message);
      if (decoded is Map && decoded['type'] == 'submitted') {
        final pollId = decoded['pollId']?.toString();
        if (pollId == null || pollId.isEmpty || pollId == widget.poll.id) {
          unawaited(ref
              .read(voxPopPollStateProvider.notifier)
              .markVoted(widget.poll.id));
        }
      }
    } catch (_) {
      // 忽略异常消息，避免影响页面渲染
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final hasPageSkin =
        headerSkinById(ref.read(displayHeaderSkinProvider)) != null ||
            (ref.read(headerSkinsEnabledProvider) &&
                ref.read(premiumSkinsProvider).active);
    final uri = widget.poll.buildEmbedUri(
      dark: BeeTokens.isDark(context),
      primaryHex: _hex(ref.read(displaySkinPrimaryColorProvider)),
      transparentBackground: hasPageSkin,
    );
    _embedUri = uri;

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(hasPageSkin
          ? Colors.transparent
          : BeeTokens.scaffoldBackground(context))
      ..addJavaScriptChannel(
        'BeePollBridge',
        onMessageReceived: _handleBridgeMessage,
      )
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => _failed = false);
        },
        onPageFinished: (_) {
          if (mounted) setState(() => _progress = 100);
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() => _failed = true);
          }
        },
        onNavigationRequest: (request) {
          final target = Uri.tryParse(request.url);
          if (PollWebViewPage.isAllowedNavigation(target, _embedUri)) {
            return NavigationDecision.navigate;
          }
          if (PollWebViewPage.isSafeExternalUri(target)) {
            unawaited(launchUrl(target!, mode: LaunchMode.externalApplication));
          }
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(uri);

    final platform = controller.platform;
    if (platform is WebKitWebViewController) {
      platform.setAllowsBackForwardNavigationGestures(true);
    }
    _controller = controller;
  }

  Future<void> _openInBrowser() async {
    final uri = widget.poll.buildBrowserUri();
    if (PollWebViewPage.isSafeExternalUri(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: ref.watch(supportPlatformProvider).isIOS ? true : false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final controller = _controller;
        if (controller != null && await controller.canGoBack()) {
          await controller.goBack();
          return;
        }
        if (!context.mounted) return;
        Navigator.of(context).pop();
      },
      child: SupportFrame(
        title: l10n.pollEntryTitle,
        actions: [
          BeeIconButton(
            key: const ValueKey('poll-open-in-browser'),
            label: l10n.helpCenterOpenInBrowser,
            icon: const BeeLineIcon('ExternalLink', size: 20),
            onPressed: _openInBrowser,
          ),
        ],
        body: BeeSupportDocument(
          view: _controller == null
              ? const SizedBox.shrink()
              : WebViewWidget(controller: _controller!),
          progress: _progress,
          failed: _failed,
          failureLabel: l10n.pollLoadFailed,
          retryLabel: l10n.helpCenterRetry,
          browserLabel: l10n.helpCenterOpenInBrowser,
          onRetry: () {
            setState(() {
              _failed = false;
              _progress = 0;
            });
            final uri = _embedUri;
            if (uri != null) {
              _controller?.loadRequest(uri);
            } else {
              _controller?.reload();
            }
          },
          onBrowser: _openInBrowser,
        ),
      ),
    );
  }
}
