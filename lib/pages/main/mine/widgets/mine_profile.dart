import 'package:beecount_ui/beecount_ui.dart';
import '../../../../utils/format_utils.dart';
import '../../../../styles/tokens.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import '../../../../utils/currencies.dart';
import '../../../shared/selectors/ledger_picker_sheet.dart';
import 'dart:io' show File;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'mine_avatar.dart';
import '../../../../providers.dart';
import '../../../../utils/format_money.dart';
import '../../../../services/system/logger_service.dart';
import '../../../../services/ui/avatar_service.dart';
import '../../../../providers/avatar_providers.dart';
import '../../../../providers/sync_providers.dart' as sp;
import '../../../../services/github/github_community_models.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/github_community_page.dart';
import '../../../shared/widgets/community_honor_widgets.dart';

/// Profile edits retain the existing avatar, nickname and cloud update services.
class _EditDisplayNameDialog extends StatefulWidget {
  const _EditDisplayNameDialog({required this.initial});

  final String initial;

  @override
  State<_EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<_EditDisplayNameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  final _focus = FocusNode();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BeeDialog(
      title: Text(l10n.mineDisplayNameEditTitle),
      content: BeeField(
        label: l10n.mineDisplayNameHint,
        focusNode: _focus,
        controller: _controller,
        maxLength: 20,
        textInputAction: TextInputAction.done,
        onSubmitted: (v) {
          if (v.trim().isNotEmpty) Navigator.pop(context, v);
        },
      ),
      actions: [
        BeeButton(
            label: l10n.commonCancel,
            kind: BeeButtonKind.secondary,
            onPressed: () => Navigator.pop(context)),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            final canSave = value.text.trim().isNotEmpty;
            return BeeButton(
                label: l10n.commonSave,
                kind: BeeButtonKind.quiet,
                compact: true,
                onPressed: canSave
                    ? () => Navigator.pop(context, _controller.text)
                    : null);
          },
        ),
      ],
    );
  }
}

/// 我的页面头部
class MineProfileBinding extends ConsumerStatefulWidget {
  const MineProfileBinding({super.key});

  @override
  ConsumerState<MineProfileBinding> createState() => MineProfileBindingState();
}

class MineProfileBindingState extends ConsumerState<MineProfileBinding> {
  // 本地 optimistic 状态：用户自己刚选完图片时立刻更新到这里，配合 setState
  // 让 UI 零延迟响应。后台同步（BeeCountCloud 拉下来的头像）落盘后通过
  // ref.watch(avatarPathProvider) 自动传播到这里；_avatarPath 只是初始化/
  // optimistic override，渲染时 avatarPathProvider 的值优先。
  String? _avatarPath;
  bool _isLoadingAvatar = true;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
  }

  Future<void> _loadAvatar() async {
    final path = await AvatarService.getAvatarPath();
    if (mounted) {
      setState(() {
        _avatarPath = path;
        _isLoadingAvatar = false;
      });
    }
  }

  Future<void> _showProfileOptions() async {
    final l10n = AppLocalizations.of(context);
    final community = ref.read(githubCommunityProvider);
    final communityProfile = community.isBound ? community.profile : null;
    final githubSubtitle = communityProfile != null
        ? [
            '@${communityProfile.login}',
            if (communityProfile.primaryTier != GitHubHonorTier.none)
              communityTierTitle(l10n, communityProfile.primaryTier),
          ].join(' · ')
        : l10n.mineProfileBindGitHubSubtitle;

    final result = await showBeeDialogRoute<String>(context,
        builder: (context) => BeeDialog(
              title: Text(l10n.mineProfileEditTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BeeMenuRow(
                    leading: const BeeLineIcon('PencilLine', size: 19),
                    title: l10n.mineDisplayNameEditTitle,
                    onTap: () => Navigator.pop(context, 'nickname'),
                  ),
                  BeeMenuRow(
                    leading: const BeeLineIcon('ImagePlus', size: 19),
                    title: l10n.mineAvatarFromGallery,
                    onTap: () => Navigator.pop(context, 'gallery'),
                  ),
                  BeeMenuRow(
                    leading: const BeeLineIcon('Camera', size: 19),
                    title: l10n.mineAvatarFromCamera,
                    onTap: () => Navigator.pop(context, 'camera'),
                  ),
                  BeeMenuRow(
                    key: const ValueKey('mine-profile-bind-github'),
                    leading: const BeeLineIcon('GitMerge', size: 19),
                    title: communityProfile != null
                        ? l10n.githubCommunityTitle
                        : l10n.mineProfileBindGitHub,
                    subtitle: githubSubtitle,
                    onTap: () => Navigator.pop(context, 'github'),
                  ),
                  if (_avatarPath != null)
                    BeeMenuRow(
                      danger: true,
                      leading: const BeeLineIcon('Trash2', size: 19),
                      title: l10n.mineAvatarDelete,
                      onTap: () => Navigator.pop(context, 'delete'),
                    ),
                ],
              ),
              actions: [
                BeeButton(
                    label: l10n.commonCancel,
                    kind: BeeButtonKind.secondary,
                    onPressed: () => Navigator.pop(context)),
              ],
            ));

    if (result == null || !mounted) return;

    if (result == 'nickname') {
      await _showEditDisplayName();
      return;
    }
    if (result == 'github') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const GitHubCommunityPage(),
        ),
      );
      return;
    }

    try {
      if (result == 'gallery') {
        final path = await AvatarService.pickAndSaveAvatar();
        if (mounted && path != null) {
          setState(() => _avatarPath = path);
          ref.invalidate(avatarPathProvider);
          await _syncAvatarToCloud(path);
        }
      } else if (result == 'camera') {
        final path = await AvatarService.takePhotoAndSaveAvatar();
        if (mounted && path != null) {
          setState(() => _avatarPath = path);
          ref.invalidate(avatarPathProvider);
          await _syncAvatarToCloud(path);
        }
      } else if (result == 'delete') {
        await AvatarService.deleteAvatar();
        if (mounted) {
          setState(() => _avatarPath = null);
          ref.invalidate(avatarPathProvider);
        }
      }
    } catch (e) {
      if (!mounted) return;
      showBeeToast(context, '${AppLocalizations.of(context).commonError}: $e',
          tone: BeeTone.error);
    }
  }

  /// 头像同步到 BeeCount Cloud（走 /api/v1/profile/avatar）。
  /// 失败仅记日志，不阻塞用户使用本地头像；iCloud/WebDAV/Supabase 场景跳过。
  Future<void> _syncAvatarToCloud(String absolutePath) async {
    try {
      final providerInstance =
          await ref.read(sp.beecountCloudProviderInstance.future);
      if (providerInstance == null) {
        logger.debug('avatar_sync', '非 BeeCount Cloud 模式，跳过头像云同步');
        return;
      }
      final file = File(absolutePath);
      if (!file.existsSync()) {
        logger.warning(
            'avatar_sync', 'upload skipped: file missing $absolutePath');
        return;
      }
      final bytes = await file.readAsBytes();
      final name = absolutePath.split('/').last;
      logger.info('avatar_sync',
          'upload start path=$absolutePath size=${bytes.length}B');
      final result = await providerInstance.uploadMyAvatar(
        bytes: bytes,
        fileName: name,
        mimeType:
            name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg',
      );
      // 上传成功后把本地 remoteVersion 立刻推到 server 的新版本，避免下一次
      // bootstrap 再触发一次重新下载自己刚传的头像。
      await AvatarService.setStoredRemoteVersion(result.avatarVersion);
      logger.info('avatar_sync',
          'upload done server_version=${result.avatarVersion} url=${result.avatarUrl}');
    } catch (e, st) {
      logger.warning('avatar_sync', 'upload failed (non-blocking): $e', st);
    }
  }

  /// 按本地时段返回问候语 + 配图(太阳/月亮)+ 图标色:5-11 早 / 11-13 午 /
  /// 13-18 下午 / 18-23 晚 / 23-5 夜。白天用太阳(暖色 amber→orange),晚上 / 夜里
  /// 用月亮(violet / indigo);图标色不随主题变。
  ({String text, IconData icon, Color color}) _greeting(AppLocalizations l10n) {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 11) {
      return (
        text: l10n.mineGreetingMorning,
        icon: Icons.wb_twilight,
        color: const Color(0xFFF59E0B),
      );
    }
    if (h >= 11 && h < 13) {
      return (
        text: l10n.mineGreetingNoon,
        icon: Icons.wb_sunny,
        color: const Color(0xFFF59E0B),
      );
    }
    if (h >= 13 && h < 18) {
      return (
        text: l10n.mineGreetingAfternoon,
        icon: Icons.wb_sunny,
        color: const Color(0xFFF97316),
      );
    }
    if (h >= 18 && h < 23) {
      return (
        text: l10n.mineGreetingEvening,
        icon: Icons.nights_stay,
        color: const Color(0xFF8B5CF6),
      );
    }
    return (
      text: l10n.mineGreetingNight,
      icon: Icons.nightlight_round,
      color: const Color(0xFF818CF8),
    );
  }

  /// 编辑用户昵称。保存写入 displayNameProvider —— 本地持久化与(仅 BeeCount
  /// Cloud 模式)云推送由 provider 的 listener 自动完成。v1 不支持清空已设昵称:
  /// trim 为空则不改动。
  ///
  /// controller 由弹窗 [_EditDisplayNameDialog] 自己持有/释放,不在本异步方法里
  /// `finally { controller.dispose() }` —— 否则取消时弹窗退场动画未结束、TextField
  /// 仍挂载就释放 controller,会触发 "used after disposed" 红屏。
  Future<void> _showEditDisplayName() async {
    final current = ref.read(displayNameProvider);
    final result = await showBeeDialogRoute<String>(context,
        builder: (_) => _EditDisplayNameDialog(initial: current));
    if (result == null || !mounted) return;
    final name = result.trim();
    if (name.isEmpty || name == current) return; // v1 不清空;无变化不写
    ref.read(displayNameProvider.notifier).state = name;
    showBeeToast(context, AppLocalizations.of(context).mineDisplayNameSaved,
        tone: BeeTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final avatarAsync = ref.watch(avatarPathProvider);
    final avatar = avatarAsync.valueOrNull ?? _avatarPath;
    final showAvatarLoading = _isLoadingAvatar && !avatarAsync.hasValue;
    final ledgerId = ref.watch(currentLedgerIdProvider);
    final ledger = ref.watch(currentLedgerProvider).valueOrNull;
    final counts = ref.watch(countsForLedgerProvider(ledgerId)).valueOrNull;
    final balance =
        ref.watch(currentBalanceProvider(ledgerId)).valueOrNull ?? 0.0;
    final hidden = ref.watch(hideAmountsProvider);
    final name = ref.watch(displayNameProvider);
    final community = ref.watch(githubCommunityProvider);
    final communityProfile = community.isBound ? community.profile : null;
    final activeTier = communityProfile?.primaryTier ?? GitHubHonorTier.none;
    final showHalo = community.prefs.showHaloAndBadge &&
        activeTier != GitHubHonorTier.none;
    final showGreeting = community.prefs.showCustomGreeting &&
        communityProfile != null &&
        activeTier != GitHubHonorTier.none;
    final l10n = AppLocalizations.of(context);
    final rawAvatar = showAvatarLoading
        ? const BeeSpinner(strokeWidth: 2)
        : avatar == null
            ? const MineDefaultAvatar()
            : Image.file(File(avatar),
                key: ValueKey(avatar),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const MineDefaultAvatar());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BeeProfile(
          profileLabel: l10n.mineProfileEditTitle,
          editLabel: l10n.mineDisplayNameEditTitle,
          nickname: name.isEmpty ? l10n.appTitle : name,
          greeting: name.isEmpty ? null : _greeting(l10n).text,
          subtitle: showGreeting
              ? communityGreetingSubtitle(l10n, communityProfile)
              : l10n.mineSlogan,
          clipAvatar: !showHalo,
          avatar: showHalo
              ? CommunityAvatarHalo(
                  tier: activeTier,
                  size: 48,
                  avatar: rawAvatar,
                )
              : rawAvatar,
          badge: showHalo
              ? CommunityHonorBadge(
                  key: const ValueKey('mine-community-badge'),
                  tier: activeTier,
                  compact: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GitHubCommunityPage(),
                    ),
                  ),
                )
              : null,
          onEdit: _showEditDisplayName,
          onTap: _showProfileOptions),
      const SizedBox(height: 12),
      BeeLedgerBalance(
        ledger: ledger == null
            ? l10n.ledgersNew
            : translateLedgerName(context, ledger.name),
        amount: formatDisplayAmount(balance,
            currencyCode: ledger?.currency ?? 'CNY',
            useCompactFormat: ref.watch(compactAmountProvider),
            isChineseLocale:
                Localizations.localeOf(context).languageCode == 'zh',
            signed: false),
        prefix: getCurrencySymbol(ledger?.currency ?? 'CNY'),
        stats: '',
        balanceLabel: l10n.mineCurrentBalance,
        currencyLabel: ledger?.currency ?? 'CNY',
        amountColor: balance < 0 ? BeeTokens.error(context) : null,
        days: '${counts?.dayCount ?? 0}',
        count: '${counts?.txCount ?? 0}',
        daysLabel: l10n.sharePosterUnitDay,
        countLabel: l10n.sharePosterUnitCount,
        onCountTap: () => ref.read(bottomTabIndexProvider.notifier).state = 0,
        hidden: hidden,
        privacyLabel: hidden ? l10n.v4AmountsShow : l10n.v4AmountsHide,
        onLedgerTap: () => showLedgerPicker(context),
        onPrivacyTap: () =>
            ref.read(hideAmountsProvider.notifier).state = !hidden,
      ),
    ]);
  }
}
