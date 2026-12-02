import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../../services/export/share_poster_data_service.dart';
import '../../../../services/export/share_poster_types.dart';
import '../../../main/analytics/bindings/analytics_data.dart';
import '../../../shared/sharing/bindings/app_promo_poster.dart';
import '../../../shared/sharing/bindings/ledger_summary_poster.dart';
import '../../../shared/sharing/bindings/month_summary_poster.dart';
import '../../../shared/sharing/bindings/user_profile_poster.dart';
import '../../../shared/sharing/bindings/year_summary_poster.dart';
import '../../../shared/widgets/community_honor_widgets.dart';

final shareCardRendererProvider =
    Provider<ShareCardRenderer>((ref) => const ShareCardRenderer());

/// Reads the existing poster projection and paints the approved fixed-size art.
class ShareCardRenderer {
  const ShareCardRenderer();

  Future<Uint8List?> generate(
    BuildContext context,
    WidgetRef ref, {
    required PosterType type,
    required bool hideIncome,
    required int ledgerId,
    int? year,
    int? month,
    DateTime? customStart,
    DateTime? customEnd,
  }) async {
    final data = SharePosterDataService(ref.read(repositoryProvider));
    final color = ref.read(primaryColorProvider);
    final community = ref.read(githubCommunityProvider);
    final Widget? communityMark = (community.isBound &&
            community.prefs.showPosterStamp &&
            community.profile!.hasPosterChopHonor)
        ? CommunityPosterChop(profile: community.profile!)
        : null;
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final Widget poster;
    switch (type) {
      case PosterType.appPromo:
        poster = AppPromoPoster(
            l10n: l, primaryColor: color, communityMark: communityMark);
      case PosterType.userProfile:
        final value = await data.calculateUserProfile(ledgerId: ledgerId);
        poster = UserProfilePoster(
            data: value,
            l10n: l,
            primaryColor: color,
            communityMark: communityMark);
      case PosterType.yearSummary:
        final value = await data.calculateYearSummary(
            ledgerId: ledgerId, year: year ?? now.year);
        poster = YearSummaryPoster(
            data: value,
            primaryColor: color,
            hideIncome: hideIncome,
            communityMark: communityMark,
            currencyCode:
                (await ref.read(repositoryProvider).getLedgerById(ledgerId))
                        ?.currency ??
                    'CNY');
      case PosterType.monthSummary:
        final value = customStart != null && customEnd != null
            ? await data.calculateCustomRangeSummary(
                ledgerId: ledgerId,
                start: customStart,
                endInclusive: customEnd,
                title: formatCustomRangeLabel(customStart, customEnd, now: now))
            : await data.calculateMonthSummary(
                ledgerId: ledgerId,
                year: year ?? now.year,
                month: month ?? now.month);
        poster = MonthSummaryPoster(
            data: value,
            primaryColor: color,
            hideIncome: hideIncome,
            communityMark: communityMark,
            currencyCode:
                (await ref.read(repositoryProvider).getLedgerById(ledgerId))
                        ?.currency ??
                    'CNY');
      case PosterType.ledgerSummary:
        final value = await data.calculateLedgerSummary(ledgerId: ledgerId);
        poster = LedgerSummaryPoster(
            data: value,
            primaryColor: color,
            hideIncome: hideIncome,
            communityMark: communityMark,
            currencyCode:
                (await ref.read(repositoryProvider).getLedgerById(ledgerId))
                        ?.currency ??
                    'CNY');
    }
    if (!context.mounted) return null;
    return capture(context, poster);
  }

  /// The fixed export canvas is independent of UI text scaling and safe insets.
  /// Every exit removes the private overlay and disposes the native image.
  Future<Uint8List?> capture(BuildContext context, Widget poster,
      {double pixelRatio = 3}) async {
    final key = GlobalKey();
    final media = MediaQuery.of(context).copyWith(
      size: const Size(750, 1334),
      padding: EdgeInsets.zero,
      viewPadding: EdgeInsets.zero,
      viewInsets: EdgeInsets.zero,
      textScaler: TextScaler.noScaling,
    );
    final entry = OverlayEntry(
        builder: (_) => Positioned(
              left: -10000,
              top: -10000,
              width: 750,
              height: 1334,
              child: MediaQuery(
                  data: media,
                  child: Material(
                      color: Colors.transparent,
                      child: RepaintBoundary(key: key, child: poster))),
            ));
    ui.Image? image;
    Overlay.of(context).insert(entry);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!context.mounted) return null;
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      image = await boundary.toImage(pixelRatio: pixelRatio);
      return (await image.toByteData(format: ui.ImageByteFormat.png))
          ?.buffer
          .asUint8List();
    } finally {
      image?.dispose();
      entry.remove();
      entry.dispose();
    }
  }
}
