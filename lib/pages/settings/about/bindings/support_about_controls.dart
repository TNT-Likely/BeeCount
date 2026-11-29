import '../../../report/share/bindings/share_card_controls.dart';
import 'package:beecount_business_ui/support.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart'
    show BeePromotionCard, BeePromotionData;
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../../services/github/github_community_models.dart';
import '../../github_community_page.dart';
import '../../help_center_page.dart';
import '../../log_center_page.dart';
import '../../privacy_policy_page.dart';
import '../../../../services/marketing/product_promos.dart';
import '../../../../utils/website_urls.dart';
import '../../../shared/branding/bee_artwork.dart';
import '../../../shared/widgets/community_honor_widgets.dart';
import '../../../../dev/component_gallery/component_gallery_page.dart';
import '../../support/bindings/feedback_link.dart';
import '../../support/bindings/support_frame.dart';
import '../../support/bindings/support_platform.dart';

class SupportAboutControls extends ConsumerStatefulWidget {
  const SupportAboutControls({super.key});
  @override
  ConsumerState<SupportAboutControls> createState() =>
      _SupportAboutControlsState();
}

class _SupportAboutControlsState extends ConsumerState<SupportAboutControls> {
  String? version;
  bool versionFailed = false;
  bool _openingFeedback = false;
  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final value = await ref.read(supportPlatformProvider).version();
      if (mounted) setState(() => version = value);
    } catch (_) {
      if (mounted) setState(() => versionFailed = true);
    }
  }

  Future<FeedbackKind?> _chooseFeedbackType() {
    final l = AppLocalizations.of(context);
    return showBeeSheet<FeedbackKind>(
      context,
      title: l.feedbackChooseType,
      child: Builder(builder: (sheetContext) {
        final iconColor = Theme.of(sheetContext).colorScheme.onSurfaceVariant;
        return SingleChildScrollView(
          child: BeeSupportActions(actions: [
            for (final (kind, title, hint, icon) in [
              (FeedbackKind.bug, l.feedbackBug, l.feedbackBugHint, 'Bug'),
              (
                FeedbackKind.question,
                l.feedbackQuestion,
                l.feedbackQuestionHint,
                'BookOpen'
              ),
              (
                FeedbackKind.feature,
                l.feedbackFeature,
                l.feedbackFeatureHint,
                'Lightbulb'
              ),
            ])
              BeeSupportAction(
                key: ValueKey(kind),
                title: title,
                subtitle: hint,
                leading: BeeLineIcon(icon, size: 20, color: iconColor),
                onTap: () {
                  if (ModalRoute.of(sheetContext)?.isCurrent == true) {
                    Navigator.pop(sheetContext, kind);
                  }
                },
              ),
          ]),
        );
      }),
    );
  }

  Future<void> _openFeedback() async {
    if (_openingFeedback) return;
    setState(() => _openingFeedback = true);
    bool opened;
    try {
      final kind = await _chooseFeedbackType();
      if (kind == null || !mounted) return;
      final platform = ref.read(supportPlatformProvider);
      final uri =
          await platform.feedbackUri(kind, Localizations.localeOf(context));
      if (!mounted) return;
      opened = await platform.launchFeedback(uri);
    } catch (_) {
      opened = false;
    } finally {
      if (mounted) setState(() => _openingFeedback = false);
    }
    if (mounted && !opened) {
      showBeeToast(context, AppLocalizations.of(context).updateCannotOpenLink,
          tone: BeeTone.error);
    }
  }

  void _story() {
    final l = AppLocalizations.of(context);
    showDialog(
        context: context,
        builder: (context) => BeeDialog(
                title: Text(l.aboutDeveloperStoryTitle),
                content: SingleChildScrollView(
                    child: Text(l.aboutDeveloperStory,
                        style: TextStyle(
                            height: 1.7,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l.commonConfirm))
                ]));
  }

  void _page(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  String _hex(Color c) => [c.r, c.g, c.b]
      .map((v) => ((v * 255).round() & 0xff).toRadixString(16).padLeft(2, '0'))
      .join();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        locale = Localizations.localeOf(context),
        platform = ref.watch(supportPlatformProvider),
        primary = ref.watch(displaySkinPrimaryColorProvider);
    final simplified =
        locale.languageCode == 'zh' && locale.countryCode != 'TW';
    Future<bool> open(String url) => platform.open(Uri.parse(url));
    BeeSupportAction social(String name, String id, String url,
            {String? asset, String icon = 'Globe'}) =>
        BeeSupportAction(
            key: ValueKey('support-social-$id'),
            title: name,
            leading: asset == null
                ? BeeLineIcon(icon,
                    size: 23, color: Theme.of(context).colorScheme.onSurface)
                : SvgPicture.asset(asset,
                    width: 23,
                    height: 23,
                    colorFilter: Theme.of(context).brightness ==
                                Brightness.dark &&
                            {'github', 'douyin'}.contains(id)
                        ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                        : null),
            onTap: () => open(url));
    final loading = ref.watch(checkUpdateLoadingProvider),
        progress = ref.watch(updateProgressProvider),
        community = ref.watch(githubCommunityProvider);
    final profile = community.isBound ? community.profile : null;
    final showUpdateRow = !platform.isIOS && !platform.isGooglePlay;
    final rate = profile?.rateLimit;
    final products = [
      (beeAssetsPromo(context), buildPromoTexts(context, l.aboutBeeAssets)),
      (beeDnsPromo(context), buildPromoTexts(context, l.aboutBeeDNS))
    ];
    String communitySubtitle() {
      if (community.loading) return l.githubTokenVerifying;
      if (community.tokenInvalid && community.hasToken) {
        return l.githubAboutEntryExpired;
      }
      if (profile != null) {
        final parts = <String>['@${profile.login}'];
        if (profile.primaryTier != GitHubHonorTier.none) {
          parts.add(communityTierTitle(l, profile.primaryTier));
        }
        if (showUpdateRow && rate != null) {
          parts.add('${rate.remaining}/${rate.limit}');
        }
        return parts.join(' · ');
      }
      return showUpdateRow
          ? l.githubAboutEntrySubtitleWithUpdate
          : l.githubAboutEntrySubtitleCommunityOnly;
    }

    return SupportFrame(
        title: l.aboutPageTitle,
        subtitle: l.aboutPageSubtitle,
        body: BeePageBody(eager: true, children: [
          BeeSupportBrand(
              logo: BeeIcon(color: primary, size: 80),
              title: l.appName,
              version: version ??
                  (versionFailed ? l.commonError : l.aboutPageLoadingVersion),
              onStory: _story,
              description: l.v4SharePosterOpenSourceBody,
              tag: '${l.appPromoTagOpenSource} · ${l.appPromoTagFree}',
              sourceLabel: l.v4SharePosterOpenSourceAction,
              recommendLabel: l.v4SharePosterRecommend,
              onSource: () => open('https://github.com/TNT-Likely/BeeCount'),
              onRecommend: () => showDialog<void>(
                  context: context,
                  builder: (_) => const ShareCardDialog(type: 'app')),
              socials: [
                social(l.aboutWebsite, 'website', WebsiteUrls.home(locale)),
                social('GitHub', 'github',
                    'https://github.com/TNT-Likely/BeeCount',
                    asset: 'assets/icons/social/github.svg'),
                if (!simplified)
                  social(l.aboutTelegram, 'telegram', 'https://t.me/beecount',
                      asset: 'assets/icons/social/telegram.svg'),
                social(l.aboutXiaohongshu, 'xiaohongshu',
                    'https://xhslink.com/m/8K1ekg7EFOq',
                    asset: 'assets/icons/social/xiaohongshu.svg'),
                social(l.aboutDouyin, 'douyin',
                    'https://v.douyin.com/YG7tUweYYyQ/',
                    asset: 'assets/icons/social/douyin.svg'),
              ]),
          if (profile != null && profile.primaryTier != GitHubHonorTier.none)
            InkWell(
              key: const ValueKey('support-github-passport'),
              borderRadius: BorderRadius.circular(18),
              onTap: () => _page(const GitHubCommunityPage()),
              child: BeeSurface(
                child: Row(
                  children: [
                    CommunityAvatarHalo(
                      tier: profile.primaryTier,
                      size: 40,
                      enabled: community.prefs.showHaloAndBadge,
                      avatar: Container(
                        color: primary.withValues(alpha: 0.18),
                        alignment: Alignment.center,
                        child: Text(
                          profile.login.isNotEmpty
                              ? profile.login.characters.first.toUpperCase()
                              : 'B',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '@${profile.login}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              CommunityHonorBadge(
                                tier: profile.primaryTier,
                                compact: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            communityGreetingSubtitle(l, profile),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    BeeLineIcon(
                      'ChevronRight',
                      size: 16,
                      color: Theme.of(context).hintColor,
                    ),
                  ],
                ),
              ),
            ),
          BeeSupportActions(actions: [
            if (showUpdateRow)
              BeeSupportAction(
                  key: const ValueKey('support-update'),
                  title: loading
                      ? l.mineCheckUpdateDetecting
                      : progress.isActive
                          ? l.mineUpdateDownloadTitle
                          : l.mineCheckUpdate,
                  subtitle: loading
                      ? l.mineCheckUpdateSubtitleDetecting
                      : progress.isActive
                          ? progress.status
                          : (profile != null
                              ? l.githubUpdateBoostedSubtitle
                              : null),
                  leading: const BeeLineIcon('RefreshCw'),
                  trailing: loading || progress.isActive
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              value: loading ? null : progress.progress))
                      : null,
                  onTap: loading || progress.isActive
                      ? null
                      : () async {
                          final container =
                              ProviderScope.containerOf(context, listen: false);
                          await platform.checkUpdate(
                            context,
                            setLoading: (value) => container
                                .read(checkUpdateLoadingProvider.notifier)
                                .state = value,
                            setProgress: (value, status) => container
                                    .read(updateProgressProvider.notifier)
                                    .state =
                                status.isEmpty
                                    ? UpdateProgress.idle()
                                    : UpdateProgress.active(value, status),
                            onConfigureGitHubToken: () =>
                                _page(const GitHubCommunityPage()),
                          );
                        }),
            BeeSupportAction(
                key: const ValueKey('support-github-community'),
                title: l.githubCommunityTitle,
                subtitle: communitySubtitle(),
                leading: const BeeLineIcon('LockKeyhole'),
                trailing: profile != null &&
                        profile.primaryTier != GitHubHonorTier.none
                    ? CommunityHonorBadge(
                        tier: profile.primaryTier,
                        compact: true,
                      )
                    : null,
                onTap: () => _page(const GitHubCommunityPage())),
            BeeSupportAction(
                key: const ValueKey('support-development'),
                title: l.aboutSupportDevelopment,
                subtitle: l.aboutSupportDevelopmentSubtitle,
                leading: const BeeLineIcon('Heart'),
                onTap: () => open(locale.languageCode == 'zh'
                    ? 'https://github.com/TNT-Likely/BeeCount/blob/main/docs/donate/README_ZH.md'
                    : 'https://github.com/TNT-Likely/BeeCount/blob/main/docs/donate/README_EN.md')),
            BeeSupportAction(
                key: const ValueKey('support-feedback'),
                title: l.mineFeedback,
                subtitle: l.mineFeedbackSubtitle,
                leading: const BeeLineIcon('MessageSquare'),
                onTap: _openingFeedback ? null : _openFeedback),
            BeeSupportAction(
                key: const ValueKey('support-logs'),
                title: l.logCenterTitle,
                subtitle: l.logCenterSubtitle,
                leading: const BeeLineIcon('Bug'),
                onTap: () => _page(const LogCenterPage())),
          ]),
          if (kDebugMode)
            BeeSupportActions(actions: [
              BeeSupportAction(
                  key: const ValueKey('support-gallery'),
                  title: 'V4 组件验收',
                  subtitle: '基础组件与业务组件 · 仅调试版',
                  leading: const BeeLineIcon('PanelsTopLeft'),
                  onTap: () => _page(const ComponentGalleryPage()))
            ]),
          BeeSectionLabel(l.aboutRelatedProducts),
          for (final product in products)
            BeePromotionCard(
                key: ValueKey('support-product-${product.$1.appStoreId}'),
                info: BeePromotionData(
                    logoAsset: product.$1.logoAsset,
                    title: product.$1.title,
                    subtitle: product.$1.subtitle,
                    introBody: product.$1.introBody,
                    brandColor: product.$1.brandColor,
                    contactEmail: product.$1.contactEmail,
                    screenshotAssets: product.$1.screenshotAssets,
                    visual: product.$1.visual),
                detailsLabel: l.aboutProductDetails,
                onOpen: () =>
                    platform.product(context, product.$1, product.$2)),
          Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
            TextButton(
                key: const ValueKey('support-changelog'),
                onPressed: () => _page(HelpCenterPage(
                    title: l.aboutChangelog,
                    initialUrl: WebsiteUrls.changelogEmbed(locale,
                        dark: Theme.of(context).brightness == Brightness.dark,
                        primaryHex: _hex(primary)))),
                child: Text(l.aboutChangelog)),
            TextButton(
                key: const ValueKey('support-privacy'),
                onPressed: () => _page(const PrivacyPolicyPage()),
                child: Text(l.aboutPrivacyPolicy))
          ]),
          if (simplified)
            Text('浙ICP备2025214907号-2A',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 11, color: Theme.of(context).hintColor)),
        ]));
  }
}
