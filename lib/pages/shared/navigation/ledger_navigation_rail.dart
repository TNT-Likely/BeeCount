import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/avatar_providers.dart';
import '../../../providers/theme_providers.dart';
import '../../../skins/premium_skins.dart';
import '../../../styles/header_skins.dart';
import '../../../styles/tokens.dart';
import '../appearance/skin_animation_scope.dart';
import '../branding/bee_artwork.dart';
import '../widgets/feature_dot.dart';

/// Left Navigation Rail for the Parallel Pages ("平行视界") workspace on iPad
/// and unfolded foldables.
///
/// Shares the exact tab destinations, active skin decoration, honey-yellow
/// quick-record button (with long-press quick-add fan), feature badges, and
/// avatar indicator as [LedgerTabBar], freeing vertical height inside both panes.
class LedgerNavigationRail extends ConsumerWidget {
  const LedgerNavigationRail({
    super.key,
    required this.currentIndex,
    required this.primaryColor,
    required this.isDark,
    required this.l10n,
    this.skin,
    this.quickAddButtonKey,
    this.onTabTap,
    this.onQuickAddTap,
    this.onQuickAddLongPressStart,
    this.onQuickAddLongPressMoveUpdate,
    this.onQuickAddLongPressEnd,
    this.onQuickAddLongPressCancel,
    this.onToggleTheme,
  });

  final int currentIndex;
  final Color primaryColor;
  final bool isDark;
  final AppLocalizations l10n;
  final HeaderSkin? skin;
  final GlobalKey? quickAddButtonKey;
  final ValueChanged<int>? onTabTap;
  final VoidCallback? onQuickAddTap;
  final GestureLongPressStartCallback? onQuickAddLongPressStart;
  final GestureLongPressMoveUpdateCallback? onQuickAddLongPressMoveUpdate;
  final GestureLongPressEndCallback? onQuickAddLongPressEnd;
  final VoidCallback? onQuickAddLongPressCancel;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runtime = ref.watch(premiumSkinsProvider);
    final colors = Theme.of(context).colorScheme;
    final fallback = BeeTokens.tabBarBackground(context).withValues(alpha: 1);
    final activePaid = runtime.active && ref.watch(headerSkinsEnabledProvider);
    final avatarPath = ref.watch(avatarPathProvider).asData?.value;
    final bgColor = activePaid
        ? Color.lerp(colors.surface, colors.primary, isDark ? .14 : .08)!
            .withValues(alpha: .96)
        : skin != null
            ? Color.lerp(fallback, primaryColor, isDark ? .09 : .055)!
            : fallback;
    final inactiveColor = isDark ? Colors.white70 : Colors.black54;
    final onPrimary =
        ThemeData.estimateBrightnessForColor(primaryColor) == Brightness.light
            ? const Color(0xFF262829)
            : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return Container(
      key: const ValueKey('ledger-navigation-rail'),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 0.8),
        boxShadow: isDark
            ? const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x101C1917),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (skin?.tabBarBuilder != null)
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: isDark ? 0.55 : 0.72,
                  child: SkinAnimationScope(
                    child: skin!.tabBarBuilder!(primaryColor, isDark),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                // Brand emblem
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 12),
                  child: BeeIcon(size: 28, color: primaryColor),
                ),
                // Primary quick-add button (tap -> focus Tab 0 recording,
                // long-press -> anchored quick-add fan).
                Tooltip(
                  message: l10n.tabRecord,
                  excludeFromSemantics: true,
                  child: GestureDetector(
                    key: quickAddButtonKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: onQuickAddTap,
                    onLongPressStart: onQuickAddLongPressStart,
                    onLongPressMoveUpdate: onQuickAddLongPressMoveUpdate,
                    onLongPressEnd: onQuickAddLongPressEnd,
                    onLongPressCancel: onQuickAddLongPressCancel,
                    child: Semantics(
                      button: true,
                      label: l10n.tabRecord,
                      excludeSemantics: true,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withValues(
                                  alpha: isDark ? 0.35 : 0.42),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          color: onPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Four primary tabs
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildRailItem(
                          index: 0,
                          icon: Icons.receipt_long_outlined,
                          activeIcon: Icons.receipt_long,
                          label: l10n.tabHome,
                          inactiveColor: inactiveColor,
                        ),
                        const SizedBox(height: 6),
                        _buildRailItem(
                          index: 1,
                          icon: Icons.pie_chart_outline_rounded,
                          activeIcon: Icons.pie_chart_rounded,
                          label: l10n.tabInsights,
                          inactiveColor: inactiveColor,
                        ),
                        const SizedBox(height: 6),
                        _buildRailItem(
                          index: 2,
                          icon: Icons.account_balance_wallet_outlined,
                          activeIcon: Icons.account_balance_wallet,
                          label: l10n.tabAssets,
                          inactiveColor: inactiveColor,
                        ),
                        const SizedBox(height: 6),
                        _buildAvatarRailItem(
                          index: 3,
                          label: l10n.tabMine,
                          inactiveColor: inactiveColor,
                          avatarPath: avatarPath,
                        ),
                      ],
                    ),
                  ),
                ),
                // Bottom theme toggle
                if (onToggleTheme != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Tooltip(
                      message: isDark
                          ? l10n.appearanceThemeModeLight
                          : l10n.appearanceThemeModeDark,
                      child: InkWell(
                        key: const ValueKey('rail-theme-toggle'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: onToggleTheme,
                        child: SizedBox(
                          width: 42,
                          height: 40,
                          child: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            size: 20,
                            color: inactiveColor,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRailItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Color inactiveColor,
  }) {
    final isActive = index == currentIndex;
    final fg = isActive ? primaryColor : inactiveColor;
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('rail-tab-$index'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTabTap == null ? null : () => onTabTap!(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            color: isActive
                ? primaryColor.withValues(alpha: isDark ? 0.18 : 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isActive ? activeIcon : icon, color: fg, size: 22),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 10,
                  color: fg,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarRailItem({
    required int index,
    required String label,
    required Color inactiveColor,
    required String? avatarPath,
  }) {
    final isActive = index == currentIndex;
    final fg = isActive ? primaryColor : inactiveColor;
    final Widget iconWidget;
    if (avatarPath != null) {
      iconWidget = Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: isActive ? Border.all(color: primaryColor, width: 1.5) : null,
          image: DecorationImage(
            image: FileImage(File(avatarPath)),
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      iconWidget = Icon(
        isActive ? Icons.person_rounded : Icons.person_outline_rounded,
        color: fg,
        size: 22,
      );
    }

    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('rail-tab-$index'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTabTap == null ? null : () => onTabTap!(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            color: isActive
                ? primaryColor.withValues(alpha: isDark ? 0.18 : 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FeatureDot(
                anchor: 'tab_mine',
                offset: const Offset(-2, 0),
                child: iconWidget,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 10,
                  color: fg,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
