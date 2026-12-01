import 'dart:math' as math;
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/github/github_community_models.dart';

/// 荣誉等级文案本地化。
String communityTierTitle(AppLocalizations l, GitHubHonorTier tier) =>
    switch (tier) {
      GitHubHonorTier.coCreator => l.githubTierCoCreator,
      GitHubHonorTier.coreContributor => l.githubTierCoreContributor,
      GitHubHonorTier.builder => l.githubTierBuilder,
      GitHubHonorTier.hiveGuardian => l.githubTierHiveGuardian,
      GitHubHonorTier.goldPatron => l.githubTierGoldPatron,
      GitHubHonorTier.supporter => l.githubTierSupporter,
      GitHubHonorTier.stargazer => l.githubTierStargazer,
      GitHubHonorTier.none => '',
    };

/// 荣誉副标题（我的页致谢问候语）。
String communityGreetingSubtitle(
    AppLocalizations l, GitHubCommunityProfile profile) {
  if (profile.isMaintainer) {
    return l.githubGreetingMaintainer(profile.login);
  }
  if (profile.isCoCreator) {
    return l.githubGreetingCoCreator(
      profile.totalCommits,
      _formatYuan(profile.donation?.amountCny ?? 0),
    );
  }
  if (profile.hasCodeHonor) {
    return l.githubGreetingContributor(
        profile.totalCommits, profile.totalMergedPrs);
  }
  if (profile.hasDonationHonor) {
    return l.githubGreetingSupporter(
        communityTierTitle(l, profile.donationTier));
  }
  return l.githubGreetingStargazer;
}

String _formatYuan(double amount) {
  if (amount == amount.roundToDouble()) return amount.toInt().toString();
  return amount.toStringAsFixed(2);
}

IconData communityTierIcon(GitHubHonorTier tier) => switch (tier) {
      GitHubHonorTier.coCreator => Icons.workspace_premium_rounded,
      GitHubHonorTier.coreContributor => Icons.bolt_rounded,
      GitHubHonorTier.builder => Icons.code_rounded,
      GitHubHonorTier.hiveGuardian => Icons.shield_rounded,
      GitHubHonorTier.goldPatron => Icons.favorite_rounded,
      GitHubHonorTier.supporter => Icons.local_cafe_rounded,
      GitHubHonorTier.stargazer => Icons.star_rounded,
      GitHubHonorTier.none => Icons.person_outline_rounded,
    };

/// 专属等级图标（最高级「蜂巢共创者」使用手绘三峰皇冠，清晰区别于其余等级）。
class CommunityTierGlyph extends StatelessWidget {
  const CommunityTierGlyph({
    super.key,
    required this.tier,
    required this.size,
    required this.color,
  });

  final GitHubHonorTier tier;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (tier == GitHubHonorTier.coCreator) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _CrownGlyphPainter(color)),
      );
    }
    return Icon(communityTierIcon(tier), size: size, color: color);
  }
}

class _CrownGlyphPainter extends CustomPainter {
  const _CrownGlyphPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final crown = Path()
      ..moveTo(w * 0.10, h * 0.78)
      ..lineTo(w * 0.06, h * 0.34)
      ..lineTo(w * 0.30, h * 0.54)
      ..lineTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.70, h * 0.54)
      ..lineTo(w * 0.94, h * 0.34)
      ..lineTo(w * 0.90, h * 0.78)
      ..close();
    canvas.drawPath(crown, Paint()..color = color);
    // 底座横条
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.80, w * 0.76, h * 0.11),
        Radius.circular(h * 0.05),
      ),
      Paint()..color = color,
    );
    // 三峰微珠
    for (final (fx, fy) in const [(0.07, 0.28), (0.50, 0.16), (0.93, 0.28)]) {
      canvas.drawCircle(Offset(w * fx, h * fy), w * 0.06, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _CrownGlyphPainter old) => old.color != color;
}

/// 社区护照卡与关于页共用的真实 GitHub 头像（无网或测试环境优雅回退首字母）。
class CommunityGitHubAvatar extends StatelessWidget {
  const CommunityGitHubAvatar({
    super.key,
    required this.profile,
    this.size = 48,
  });

  final GitHubCommunityProfile profile;
  final double size;

  static String? resolvedUrlFor(GitHubCommunityProfile profile) {
    final explicit = profile.avatarUrl?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final login = profile.login.trim();
    if (login.isEmpty) return null;
    return 'https://github.com/${Uri.encodeComponent(login)}.png?size=160';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = (profile.displayName?.isNotEmpty == true)
        ? profile.displayName!
        : profile.login;
    final initial =
        display.isNotEmpty ? display.characters.first.toUpperCase() : 'B';
    final fallback = Container(
      width: size,
      height: size,
      color: theme.colorScheme.primary.withValues(alpha: 0.18),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.40,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );

    final url = resolvedUrlFor(profile);
    if (url == null) return fallback;

    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSync) {
        if (wasSync || frame != null) return child;
        return fallback;
      },
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

/// 荣誉胶囊徽章（用于「我的」页昵称旁、关于页护照卡与社区详情页）。
class CommunityHonorBadge extends StatelessWidget {
  const CommunityHonorBadge({
    super.key,
    required this.tier,
    this.compact = false,
    this.onTap,
  });

  final GitHubHonorTier tier;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (tier == GitHubHonorTier.none) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final palette = _badgePalette(tier, dark);

    final badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        gradient: palette.gradient,
        color: palette.gradient == null ? palette.bg : null,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border, width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CommunityTierGlyph(
            tier: tier,
            size: compact ? 11.5 : 13,
            color: palette.icon,
          ),
          const SizedBox(width: 4),
          Text(
            communityTierTitle(l, tier),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: palette.fg,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return badge;
    return GestureDetector(onTap: onTap, child: badge);
  }
}

/// 头像外圈荣誉光环 + 右下角微型角标（不裁切外圈光环，内部圆裁头像）。
class CommunityAvatarHalo extends StatelessWidget {
  const CommunityAvatarHalo({
    super.key,
    required this.tier,
    required this.avatar,
    this.size = 48,
    this.enabled = true,
  });

  final GitHubHonorTier tier;
  final Widget avatar;
  final double size;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && tier != GitHubHonorTier.none;
    if (!active) {
      return SizedBox(
        width: size,
        height: size,
        child: ClipOval(child: avatar),
      );
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ringPadding = tier == GitHubHonorTier.coCreator
        ? 4.8
        : (tier == GitHubHonorTier.hiveGuardian ? 4.5 : 3.5);
    final total = size + ringPadding * 2;
    final dotSize = (size * 0.36).clamp(15.0, 20.0);
    final palette = _badgePalette(tier, dark);

    return SizedBox(
      width: total,
      height: total,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _AvatarHaloRingPainter(tier: tier, dark: dark),
            ),
          ),
          SizedBox(
            width: size,
            height: size,
            child: ClipOval(child: avatar),
          ),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dark ? const Color(0xFF1E242C) : Colors.white,
                border: Border.all(
                  color: tier == GitHubHonorTier.coCreator
                      ? const Color(0xFFF8C91C).withValues(alpha: 0.72)
                      : (dark
                          ? Colors.white.withValues(alpha: 0.18)
                          : Colors.black.withValues(alpha: 0.08)),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.35 : 0.14),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: CommunityTierGlyph(
                tier: tier,
                size: dotSize * 0.60,
                color: palette.icon,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarHaloRingPainter extends CustomPainter {
  const _AvatarHaloRingPainter({required this.tier, required this.dark});

  final GitHubHonorTier tier;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 1.5;

    if (tier == GitHubHonorTier.stargazer) {
      final paint = Paint()
        ..color = (dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))
            .withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      const dashes = 18;
      const step = (math.pi * 2) / dashes;
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          i * step,
          step * 0.56,
          false,
          paint,
        );
      }
      return;
    }

    final colors = switch (tier) {
      GitHubHonorTier.coCreator => const [
          Color(0xFFF8C91C),
          Color(0xFFD97706),
          Color(0xFF2E7D78),
          Color(0xFF5FB4AD),
          Color(0xFF3B5284),
          Color(0xFFF8C91C),
        ],
      GitHubHonorTier.coreContributor => const [
          Color(0xFF2E7D78),
          Color(0xFF5FB4AD),
          Color(0xFF3B5284),
          Color(0xFF7C96D6),
          Color(0xFF2E7D78),
        ],
      GitHubHonorTier.builder => const [
          Color(0xFF2E7D78),
          Color(0xFF67B8B0),
          Color(0xFF2E7D78),
        ],
      GitHubHonorTier.hiveGuardian => const [
          Color(0xFFB86B11),
          Color(0xFFF8C91C),
          Color(0xFFFFF3C4),
          Color(0xFFD97706),
          Color(0xFFB86B11),
        ],
      GitHubHonorTier.goldPatron => const [
          Color(0xFFC87A19),
          Color(0xFFF8C91C),
          Color(0xFFFDE68A),
          Color(0xFFB45309),
          Color(0xFFC87A19),
        ],
      GitHubHonorTier.supporter => const [
          Color(0xFFE5B869),
          Color(0xFFF3D598),
          Color(0xFFC87A19),
          Color(0xFFE5B869),
        ],
      _ => const [Color(0xFFF8C91C), Color(0xFFF8C91C)],
    };

    final strokeWidth = switch (tier) {
      GitHubHonorTier.coCreator => 3.0,
      GitHubHonorTier.coreContributor || GitHubHonorTier.goldPatron => 2.6,
      GitHubHonorTier.hiveGuardian => 2.2,
      _ => 2.0,
    };

    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = SweepGradient(colors: colors).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, paint);

    // 蜂巢守护者与蜂巢共创者额外增加外圈极细金丝线，突出最高级尊荣质感
    if (tier == GitHubHonorTier.hiveGuardian ||
        tier == GitHubHonorTier.coCreator) {
      final outer = Paint()
        ..color = const Color(0xFFF8C91C).withValues(alpha: dark ? 0.72 : 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.95;
      canvas.drawCircle(center, radius + 1.5, outer);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarHaloRingPainter old) =>
      old.tier != tier || old.dark != dark;
}

class _BadgePalette {
  const _BadgePalette({
    required this.fg,
    required this.icon,
    required this.border,
    this.bg,
    this.gradient,
  });

  final Color fg;
  final Color icon;
  final Color border;
  final Color? bg;
  final Gradient? gradient;
}

_BadgePalette _badgePalette(GitHubHonorTier tier, bool dark) {
  switch (tier) {
    case GitHubHonorTier.coCreator:
      return _BadgePalette(
        fg: dark ? const Color(0xFFFFF5D6) : const Color(0xFF1B2832),
        icon: dark ? const Color(0xFFF8C91C) : const Color(0xFFC47A10),
        border: const Color(0xFFD9931E).withValues(alpha: dark ? 0.62 : 0.52),
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0x4DF8C91C), Color(0x425FB4AD)]
              : const [Color(0x52F8C91C), Color(0x3D2E7D78)],
        ),
      );
    case GitHubHonorTier.coreContributor:
      return _BadgePalette(
        fg: dark ? const Color(0xFFB5D6F5) : const Color(0xFF244A5C),
        icon: dark ? const Color(0xFF7ED4CC) : const Color(0xFF2E7D78),
        border: (dark ? const Color(0xFF7C96D6) : const Color(0xFF2E7D78))
            .withValues(alpha: 0.36),
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0x385FB4AD), Color(0x387C96D6)]
              : const [Color(0x2E2E7D78), Color(0x2E3B5284)],
        ),
      );
    case GitHubHonorTier.builder:
      return _BadgePalette(
        fg: dark ? const Color(0xFF86DCD4) : const Color(0xFF1F635E),
        icon: dark ? const Color(0xFF86DCD4) : const Color(0xFF2E7D78),
        border: (dark ? const Color(0xFF5FB4AD) : const Color(0xFF2E7D78))
            .withValues(alpha: 0.32),
        bg: (dark ? const Color(0xFF5FB4AD) : const Color(0xFF2E7D78))
            .withValues(alpha: dark ? 0.18 : 0.13),
      );
    case GitHubHonorTier.hiveGuardian:
      return _BadgePalette(
        fg: dark ? const Color(0xFFFDE08A) : const Color(0xFF8C450C),
        icon: dark ? const Color(0xFFF8C91C) : const Color(0xFFB86814),
        border: (dark ? const Color(0xFFF8C91C) : const Color(0xFFC87A19))
            .withValues(alpha: 0.44),
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0x3DF8C91C), Color(0x33E07466)]
              : const [Color(0x3DF8C91C), Color(0x29B84A42)],
        ),
      );
    case GitHubHonorTier.goldPatron:
    case GitHubHonorTier.supporter:
      return _BadgePalette(
        fg: dark ? const Color(0xFFF8CA6B) : const Color(0xFF9A580A),
        icon: dark ? const Color(0xFFF8CA6B) : const Color(0xFFC87A19),
        border: (dark ? const Color(0xFFF5B84E) : const Color(0xFFC87A19))
            .withValues(alpha: 0.34),
        bg: (dark ? const Color(0xFFF5B84E) : const Color(0xFFC87A19))
            .withValues(alpha: dark ? 0.18 : 0.13),
      );
    case GitHubHonorTier.stargazer:
    case GitHubHonorTier.none:
      return _BadgePalette(
        fg: dark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
        icon: dark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
        border: (dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))
            .withValues(alpha: 0.25),
        bg: (dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))
            .withValues(alpha: 0.14),
      );
  }
}

/// 方案 A · 纸面落款印（供 750pt 瑞士印刷风分享海报与年度报告封底使用）。
///
/// 在 `#FFFFFA` 暖纸右下留白处以极简双字宋体细框方印 + 英文身份/GitHub ID 呈现：
/// - 双重共创者 / 作者：朱砂印「共创」(`#B34237`) + `CO-CREATOR`
/// - 代码贡献者：靛青印「筑巢」(`#2C6B66`) + `CONTRIBUTOR`
/// - 捐赠支持者：琥珀印「暖蜜」(`#B86814`) + `SUPPORTER`
class CommunityPosterChop extends StatelessWidget {
  const CommunityPosterChop({
    super.key,
    required this.profile,
    this.scale = 1.0,
  });

  final GitHubCommunityProfile profile;
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (!profile.hasPosterChopHonor) return const SizedBox.shrink();

    final String chopChars;
    final String roleLabel;
    final Color inkColor;
    if (profile.isCoCreator) {
      chopChars = '共创';
      roleLabel = 'CO-CREATOR';
      inkColor = const Color(0xFFB34237);
    } else if (profile.hasCodeHonor) {
      chopChars = '筑巢';
      roleLabel = 'CONTRIBUTOR';
      inkColor = const Color(0xFF2C6B66);
    } else {
      chopChars = '暖蜜';
      roleLabel = 'SUPPORTER';
      inkColor = const Color(0xFFB86814);
    }

    final boxSize = 72.0 * scale;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              roleLabel,
              style: TextStyle(
                fontSize: 16 * scale,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5 * scale,
                height: 1.25,
                color: inkColor,
              ),
            ),
            SizedBox(height: 3 * scale),
            Text(
              '@${profile.login}',
              style: TextStyle(
                fontSize: 15 * scale,
                height: 1.25,
                fontFamily: 'monospace',
                color: const Color(0xFF8C8D88),
              ),
            ),
          ],
        ),
        SizedBox(width: 14 * scale),
        SizedBox(
          width: boxSize,
          height: boxSize,
          child: CustomPaint(
            painter: _WoodblockChopPainter(
              inkColor: inkColor,
              topChar: chopChars[0],
              bottomChar: chopChars[1],
            ),
          ),
        ),
      ],
    );
  }
}

class _WoodblockChopPainter extends CustomPainter {
  const _WoodblockChopPainter({
    required this.inkColor,
    required this.topChar,
    required this.bottomChar,
  });

  final Color inkColor;
  final String topChar;
  final String bottomChar;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.05, s * 0.05, s * 0.90, s * 0.90),
      Radius.circular(s * 0.125),
    );
    final inner = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.125, s * 0.125, s * 0.75, s * 0.75),
      Radius.circular(s * 0.075),
    );

    canvas.drawRRect(
      outer,
      Paint()..color = inkColor.withValues(alpha: 0.06),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..color = inkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.042).clamp(1.2, 3.2),
    );
    canvas.drawRRect(
      inner,
      Paint()
        ..color = inkColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.016).clamp(0.6, 1.4),
    );

    void paintChar(String ch, double centerY) {
      final tp = TextPainter(
        text: TextSpan(
          text: ch,
          style: TextStyle(
            color: inkColor,
            fontSize: s * 0.295,
            fontWeight: FontWeight.w700,
            height: 1.0,
            fontFamily: 'Songti SC',
            fontFamilyFallback: const [
              'STSong',
              'Noto Serif CJK SC',
              'Georgia',
              'serif',
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((s - tp.width) / 2, centerY - tp.height / 2));
    }

    paintChar(topChar, s * 0.34);
    paintChar(bottomChar, s * 0.67);
  }

  @override
  bool shouldRepaint(covariant _WoodblockChopPainter old) =>
      old.inkColor != inkColor ||
      old.topChar != topChar ||
      old.bottomChar != bottomChar;
}

/// 展示完整的 7 级社区荣誉体系（头像光环 + 徽章 + 解锁条件 + 对应皮肤/落款印）。
Future<void> showCommunityHonorTiersSheet(
  BuildContext context, {
  GitHubCommunityProfile? profile,
}) {
  final l = AppLocalizations.of(context);
  return showBeeSheet<void>(
    context,
    title: l.githubHonorTiersTitle,
    child: _CommunityHonorTiersBody(profile: profile),
  );
}

class _CommunityHonorTiersBody extends StatelessWidget {
  const _CommunityHonorTiersBody({this.profile});

  final GitHubCommunityProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hint = theme.hintColor;
    final dark = theme.brightness == Brightness.dark;
    final cardSoft = BeeCardTheme.of(context).soft;

    final entries = <({
      GitHubHonorTier tier,
      String badgeChar,
      String rule,
      String reward,
    })>[
      (
        tier: GitHubHonorTier.stargazer,
        badgeChar: '星',
        rule: l.githubHonorRuleStargazer,
        reward: l.githubHonorRewardStargazer,
      ),
      (
        tier: GitHubHonorTier.builder,
        badgeChar: '筑',
        rule: l.githubHonorRuleBuilder,
        reward: l.githubHonorRewardCode,
      ),
      (
        tier: GitHubHonorTier.coreContributor,
        badgeChar: '核',
        rule: l.githubHonorRuleCoreContributor,
        reward: l.githubHonorRewardCode,
      ),
      (
        tier: GitHubHonorTier.supporter,
        badgeChar: '暖',
        rule: l.githubHonorRuleSupporter,
        reward: l.githubHonorRewardDonation,
      ),
      (
        tier: GitHubHonorTier.goldPatron,
        badgeChar: '金',
        rule: l.githubHonorRuleGoldPatron,
        reward: l.githubHonorRewardDonation,
      ),
      (
        tier: GitHubHonorTier.hiveGuardian,
        badgeChar: '守',
        rule: l.githubHonorRuleHiveGuardian,
        reward: l.githubHonorRewardDonation,
      ),
      (
        tier: GitHubHonorTier.coCreator,
        badgeChar: '共',
        rule: l.githubHonorRuleCoCreator,
        reward: l.githubHonorRewardCoCreator,
      ),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: SingleChildScrollView(
        key: const ValueKey('community-honor-tiers-scroll'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.githubHonorTiersSubtitle,
              style: TextStyle(fontSize: 12.5, height: 1.5, color: hint),
            ),
            const SizedBox(height: 12),
            for (final item in entries) ...[
              _buildTierRow(
                context,
                l,
                item.tier,
                item.badgeChar,
                item.rule,
                item.reward,
                dark: dark,
                cardSoft: cardSoft,
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTierRow(
    BuildContext context,
    AppLocalizations l,
    GitHubHonorTier tier,
    String badgeChar,
    String rule,
    String reward, {
    required bool dark,
    required Color cardSoft,
  }) {
    final theme = Theme.of(context);
    final hint = theme.hintColor;
    final isCurrent = profile != null && profile!.primaryTier == tier;
    final isUnlocked = profile != null && profile!.hasUnlockedTier(tier);
    final isSupreme = tier == GitHubHonorTier.coCreator;

    String? statusLabel;
    Color statusColor = const Color(0xFF16A34A);
    if (isCurrent) {
      statusLabel = isSupreme
          ? l.githubHonorTierCurrentHighest
          : l.githubHonorTierCurrent;
      statusColor = isSupreme ? const Color(0xFFC47A10) : const Color(0xFF16A34A);
    } else if (isUnlocked) {
      statusLabel = l.githubHonorTierUnlocked;
      statusColor = const Color(0xFF16A34A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: isCurrent
            ? (dark
                ? const Color(0x22F8C91C)
                : const Color(0x1CF8C91C))
            : cardSoft.withValues(alpha: dark ? 0.55 : 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent
              ? const Color(0xFFD9931E).withValues(alpha: 0.65)
              : theme.dividerColor.withValues(alpha: dark ? 0.22 : 0.35),
          width: isCurrent ? 1.25 : 0.8,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: CommunityAvatarHalo(
              tier: tier,
              size: 38,
              avatar: Container(
                color: const Color(0xFFF8C91C).withValues(alpha: dark ? 0.24 : 0.28),
                alignment: Alignment.center,
                child: Text(
                  badgeChar,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: dark ? const Color(0xFFFFF4CC) : const Color(0xFF5A3B08),
                  ),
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
                    CommunityHonorBadge(tier: tier, compact: true),
                    if (statusLabel != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  rule,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reward,
                  style: TextStyle(
                    fontSize: 11,
                    color: hint,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
