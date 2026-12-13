import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/github_community_provider.dart';
import '../../providers/theme_providers.dart';
import '../../services/github/github_community_models.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
import '../shared/widgets/community_honor_widgets.dart';
import 'header_skin_page.dart';
import 'support/bindings/support_platform.dart';

/// GitHub Token 配置、生态贡献统计、捐赠核验与社区荣誉奖励管理页。
class GitHubCommunityPage extends ConsumerStatefulWidget {
  const GitHubCommunityPage({super.key});

  @override
  ConsumerState<GitHubCommunityPage> createState() =>
      _GitHubCommunityPageState();
}

class _GitHubCommunityPageState extends ConsumerState<GitHubCommunityPage> {
  final _tokenController = TextEditingController();
  bool _obscureToken = true;

  static const String _createTokenUrl =
      'https://github.com/settings/tokens/new?description=BeeCount&scopes=';
  static const String _donationIssueUrl =
      'https://github.com/TNT-Likely/BeeCount/issues/new?template=donation_info.yml';

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _submitToken() async {
    final raw = _tokenController.text.trim();
    if (raw.isEmpty) return;
    FocusScope.of(context).unfocus();
    final ok =
        await ref.read(githubCommunityProvider.notifier).saveAndVerifyToken(raw);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    if (ok) {
      _tokenController.clear();
      showBeeToast(context, l.githubTokenVerifySuccess, tone: BeeTone.success);
    }
  }

  Future<void> _confirmUnbind() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => BeeDialog(
        title: Text(l.githubUnbindTitle),
        content: Text(l.githubUnbindMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l.githubUnbindConfirm,
              style: TextStyle(color: Theme.of(dialogContext).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(githubCommunityProvider.notifier).clearToken();
      if (mounted) {
        showBeeToast(context, l.githubUnboundToast, tone: BeeTone.success);
      }
    }
  }

  Future<void> _openUrl(String url) async {
    final opened = await ref.read(supportPlatformProvider).open(Uri.parse(url));
    if (!opened && mounted) {
      showBeeToast(context, AppLocalizations.of(context).updateCannotOpenLink,
          tone: BeeTone.error);
    }
  }

  String _repoRole(GitHubEcosystemRepo repo, Locale locale) {
    if (locale.languageCode != 'zh') return repo.roleEn;
    final traditional = locale.scriptCode == 'Hant' ||
        const {'TW', 'HK', 'MO'}.contains(locale.countryCode);
    return traditional ? repo.roleZhTw : repo.roleZh;
  }

  String _errorMessage(AppLocalizations l, GitHubCommunityState state) {
    return switch (state.errorKind) {
      GitHubCommunityErrorKind.invalidToken => l.githubTokenInvalidError,
      GitHubCommunityErrorKind.rateLimited => l.githubRateLimitedError,
      GitHubCommunityErrorKind.network => l.githubNetworkError,
      GitHubCommunityErrorKind.none => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(githubCommunityProvider);
    final platform = ref.watch(supportPlatformProvider);
    final showUpdateBoost = !platform.isIOS && !platform.isGooglePlay;
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return V4PageScaffold(
      body: Column(
        children: [
          BeePageHeader(
            title: l.githubCommunityTitle,
            leading: const BackButton(),
            actions: [
              if (state.isBound)
                BeeIconButton(
                  key: const ValueKey('github-refresh-btn'),
                  label: l.githubRefreshAction,
                  icon: state.loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const BeeLineIcon('RefreshCw', size: 19),
                  onPressed: state.loading
                      ? null
                      : () async {
                          final ok = await ref
                              .read(githubCommunityProvider.notifier)
                              .refresh();
                          if (ok && context.mounted) {
                            showBeeToast(context, l.githubRefreshSuccess,
                                tone: BeeTone.success);
                          }
                        },
                ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                17,
                8,
                17,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              children: [
                if (!state.isBound)
                  _buildBindSection(
                    context,
                    l,
                    state,
                    showUpdateBoost: showUpdateBoost,
                  )
                else ...[
                  _buildPassportCard(
                    context,
                    l,
                    state.profile!,
                    state.prefs,
                    showUpdateBoost: showUpdateBoost,
                  ),
                  const SizedBox(height: 14),
                  _buildContributionCard(context, l, state.profile!, locale),
                  const SizedBox(height: 14),
                  _buildDonationCard(
                    context,
                    l,
                    state.profile!,
                    allowExternalDonorForm: !platform.isIOS,
                  ),
                  const SizedBox(height: 14),
                  _buildRewardsCard(context, l, state),
                  const SizedBox(height: 14),
                  _buildTokenManageCard(context, l, state),
                ],
                if (state.errorKind != GitHubCommunityErrorKind.none &&
                    !state.loading) ...[
                  const SizedBox(height: 12),
                  BeeSurface(
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            size: 18, color: colors.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage(l, state),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.error,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBindSection(
    BuildContext context,
    AppLocalizations l,
    GitHubCommunityState state, {
    required bool showUpdateBoost,
  }) {
    final theme = Theme.of(context);
    final hint = theme.hintColor;
    final invalid = state.tokenInvalid && state.hasToken;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BeeSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      invalid
                          ? l.githubTokenExpiredTitle
                          : l.githubTokenSetupTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (showUpdateBoost)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (invalid
                                ? theme.colorScheme.error
                                : const Color(0xFFD97706))
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        invalid ? l.githubTokenExpiredTag : l.githubQuotaAnonTag,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: invalid
                              ? theme.colorScheme.error
                              : const Color(0xFFD97706),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                invalid
                    ? l.githubTokenExpiredDesc(state.maskedToken)
                    : (showUpdateBoost
                        ? l.githubTokenSetupDescWithUpdate
                        : l.githubTokenSetupDescCommunityOnly),
                style: TextStyle(fontSize: 12.5, height: 1.55, color: hint),
              ),
              const SizedBox(height: 14),
              BeeField(
                key: const ValueKey('github-token-input'),
                controller: _tokenController,
                label: l.githubTokenInputLabel,
                hint: 'ghp_... / github_pat_...',
                obscure: _obscureToken,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submitToken(),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscureToken = !_obscureToken),
                  icon: Icon(
                    _obscureToken
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: BeeButton(
                      key: const ValueKey('github-token-verify-btn'),
                      label: state.loading
                          ? l.githubTokenVerifying
                          : l.githubTokenVerifyAndSave,
                      onPressed: state.loading ? null : _submitToken,
                    ),
                  ),
                  const SizedBox(width: 8),
                  BeeButton(
                    key: const ValueKey('github-token-create-btn'),
                    label: l.githubTokenCreateAction,
                    kind: BeeButtonKind.secondary,
                    onPressed: () => _openUrl(_createTokenUrl),
                  ),
                ],
              ),
              if (invalid) ...[
                const SizedBox(height: 8),
                BeeButton(
                  label: l.githubUnbindConfirm,
                  kind: BeeButtonKind.quiet,
                  onPressed: state.loading ? null : _confirmUnbind,
                ),
              ],
              const SizedBox(height: 10),
              Text(
                l.githubTokenSecurityNote,
                style: TextStyle(fontSize: 11.5, height: 1.5, color: hint),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        BeeSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.githubBenefitsTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('github-honor-tiers-btn-unbound'),
                    onPressed: () => showCommunityHonorTiersSheet(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l.githubHonorTiersAction,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (showUpdateBoost)
                _BenefitLine(
                  icon: 'Zap',
                  title: l.githubBenefitQuotaTitle,
                  trailing: '60 → 5,000 / h',
                ),
              _BenefitLine(
                icon: 'GitMerge',
                title: l.githubBenefitReposTitle,
                trailing: l.githubBenefitReposValue,
              ),
              _BenefitLine(
                icon: 'Heart',
                title: l.githubBenefitDonationTitle,
                trailing: l.githubBenefitDonationValue,
              ),
              _BenefitLine(
                icon: 'Sparkles',
                title: l.githubBenefitRewardsTitle,
                trailing: l.githubBenefitRewardsValue,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPassportCard(
    BuildContext context,
    AppLocalizations l,
    GitHubCommunityProfile profile,
    GitHubRewardPreferences prefs, {
    required bool showUpdateBoost,
  }) {
    final theme = Theme.of(context);
    final hint = theme.hintColor;
    final rate = profile.rateLimit;
    final name = (profile.displayName?.isNotEmpty == true)
        ? profile.displayName!
        : profile.login;

    return BeeSurface(
      key: const ValueKey('github-passport-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CommunityAvatarHalo(
                tier: profile.primaryTier,
                size: 48,
                enabled: prefs.showHaloAndBadge,
                avatar: CommunityGitHubAvatar(
                  profile: profile,
                  size: 48,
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
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        CommunityHonorBadge(
                          tier: profile.primaryTier,
                          onTap: () => showCommunityHonorTiersSheet(
                            context,
                            profile: profile,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '@${profile.login} · ${profile.starredMainRepo ? l.githubStarredMain : l.githubNotStarredMain}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: hint),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          key: const ValueKey('github-honor-tiers-btn'),
                          onTap: () => showCommunityHonorTiersSheet(
                            context,
                            profile: profile,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l.githubHonorTiersAction,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 15,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (rate != null && showUpdateBoost) ...[
            const SizedBox(height: 14),
            const BeeDivider(height: 0.6),
            const SizedBox(height: 11),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l.githubApiQuotaLabel,
                  style: TextStyle(fontSize: 12, color: hint),
                ),
                Text(
                  '${rate.remaining} / ${rate.limit}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: rate.remaining > 100
                        ? const Color(0xFF16A34A)
                        : theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: rate.ratio,
                minHeight: 6,
                backgroundColor: BeeCardTheme.of(context).soft,
                color: rate.remaining > 100
                    ? const Color(0xFF16A34A)
                    : theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContributionCard(
    BuildContext context,
    AppLocalizations l,
    GitHubCommunityProfile profile,
    Locale locale,
  ) {
    final hint = Theme.of(context).hintColor;
    final activeRepos = profile.nonEmptyContributions;
    final repoByName = {for (final r in kBeeCountEcosystemRepos) r.name: r};

    return BeeSurface(
      key: const ValueKey('github-contributions-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.githubContributionsTitle,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l.githubReposCoverage(
                  activeRepos.length,
                  kBeeCountEcosystemRepos.length,
                ),
                style: TextStyle(fontSize: 11.5, color: hint),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  value: '${profile.totalCommits}',
                  label: l.githubStatCommits,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  value: '${profile.totalMergedPrs}',
                  label: l.githubStatMergedPrs,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  value: '${profile.totalIssues}',
                  label: l.githubStatIssues,
                ),
              ),
            ],
          ),
          if (activeRepos.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (var i = 0; i < activeRepos.length; i++) ...[
              if (i > 0) const BeeDivider(height: 0.6),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TNT-Likely/${activeRepos[i].repo}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (repoByName[activeRepos[i].repo] != null)
                            Text(
                              _repoRole(
                                  repoByName[activeRepos[i].repo]!, locale),
                              style: TextStyle(fontSize: 11, color: hint),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      [
                        if (activeRepos[i].commits > 0)
                          '${activeRepos[i].commits} commits',
                        if (activeRepos[i].mergedPrs > 0)
                          '${activeRepos[i].mergedPrs} PR',
                        if (activeRepos[i].issues > 0)
                          '${activeRepos[i].issues} Issue',
                      ].join(' · '),
                      style: TextStyle(fontSize: 11.5, color: hint),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            const SizedBox(height: 10),
            Text(
              l.githubContributionsEmpty,
              style: TextStyle(fontSize: 12, color: hint, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDonationCard(
    BuildContext context,
    AppLocalizations l,
    GitHubCommunityProfile profile, {
    required bool allowExternalDonorForm,
  }) {
    final hint = Theme.of(context).hintColor;
    final donation = profile.donation;
    final hasDonorRecord = donation != null && donation.amountCny > 0;

    return BeeSurface(
      key: const ValueKey('github-donation-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.githubDonationTitle,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (profile.hasDonationHonor)
                CommunityHonorBadge(
                  tier: profile.isMaintainer && !hasDonorRecord
                      ? GitHubHonorTier.coCreator
                      : profile.donationTier,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasDonorRecord) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '¥${donation.amountCny == donation.amountCny.roundToDouble() ? donation.amountCny.toInt() : donation.amountCny.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD97706),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l.githubDonationVerified,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l.githubDonationThanks,
              style: TextStyle(fontSize: 12, color: hint, height: 1.5),
            ),
          ] else if (profile.isMaintainer) ...[
            Text(
              l.githubMaintainerHonorNote,
              style: TextStyle(fontSize: 12.5, color: hint, height: 1.5),
            ),
          ] else ...[
            Text(
              l.githubDonationNotFound(profile.login),
              style: TextStyle(fontSize: 12, color: hint, height: 1.5),
            ),
            if (allowExternalDonorForm) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: BeeButton(
                  label: l.githubDonationRegisterAction,
                  kind: BeeButtonKind.secondary,
                  onPressed: () => _openUrl(_donationIssueUrl),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildRewardsCard(
    BuildContext context,
    AppLocalizations l,
    GitHubCommunityState state,
  ) {
    final profile = state.profile!;
    final notifier = ref.read(githubCommunityProvider.notifier);
    final skinsEnabled = ref.watch(headerSkinsEnabledProvider);
    final unlockedCount = profile.unlockedCommunitySkinIds.length;

    return BeeSurface(
      key: const ValueKey('github-rewards-card'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.githubRewardsTitle,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (skinsEnabled && unlockedCount > 0)
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const HeaderSkinPage(),
                      ),
                    ),
                    child: Text(l.githubRewardsOpenSkins(unlockedCount)),
                  ),
              ],
            ),
          ),
          BeeToggleRow(
            title: l.githubRewardHaloTitle,
            subtitle: l.githubRewardHaloDesc,
            leading: const BeeLineIcon('Award', size: 19),
            value: state.prefs.showHaloAndBadge,
            onChanged: (v) => notifier.updatePreferences(showHaloAndBadge: v),
          ),
          const BeeDivider(inset: 12, height: 0.6),
          BeeToggleRow(
            title: l.githubRewardGreetingTitle,
            subtitle: l.githubRewardGreetingDesc,
            leading: const BeeLineIcon('Sparkles', size: 19),
            value: state.prefs.showCustomGreeting,
            onChanged: (v) =>
                notifier.updatePreferences(showCustomGreeting: v),
          ),
          if (profile.hasPosterChopHonor) ...[
            const BeeDivider(inset: 12, height: 0.6),
            BeeToggleRow(
              title: l.githubRewardPosterChopTitle,
              subtitle: l.githubRewardPosterChopDesc,
              leading: const BeeLineIcon('Bookmark', size: 19),
              value: state.prefs.showPosterStamp,
              onChanged: (v) => notifier.updatePreferences(showPosterStamp: v),
            ),
            if (state.prefs.showPosterStamp)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFEFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE8E7DD)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.githubRewardPosterChopPreview,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF8C8D88),
                          ),
                        ),
                      ),
                      CommunityPosterChop(profile: profile, scale: 0.56),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildTokenManageCard(
    BuildContext context,
    AppLocalizations l,
    GitHubCommunityState state,
  ) {
    final hint = Theme.of(context).hintColor;
    return BeeSurface(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.githubCurrentTokenLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  state.maskedToken,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: hint,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: const ValueKey('github-unbind-btn'),
            onPressed: state.loading ? null : _confirmUnbind,
            child: Text(
              l.githubUnbindAction,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: BeeCardTheme.of(context).soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor),
          ),
        ],
      ),
    );
  }
}

class _BenefitLine extends StatelessWidget {
  const _BenefitLine({
    required this.icon,
    required this.title,
    required this.trailing,
  });

  final String icon;
  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          BeeLineIcon(icon, size: 16, color: hint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 12.5)),
          ),
          Text(
            trailing,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: hint,
            ),
          ),
        ],
      ),
    );
  }
}
