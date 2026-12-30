import 'dart:async';
import 'dart:math' as math;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db.dart' show Category;

/// Identifies which pane of the Parallel Pages ("平行视界") workspace a subtree
/// currently occupies.
enum ParallelPaneRole { none, primary, secondary }

/// Active selection state for Left-pane highlights & Master–Detail coordination.
final parallelSelectedTransactionIdProvider =
    StateProvider<int?>((ref) => null);

final parallelSelectedAccountIdProvider = StateProvider<int?>((ref) => null);
final parallelSelectedAccountExpandStatementProvider =
    StateProvider<bool>((ref) => false);

/// Default selection key for Mine tab's Right pane ('appearance' by default).
final parallelSelectedMineKeyProvider =
    StateProvider<String>((ref) => 'appearance');

/// Selection descriptor for Tab 1 (Insights) -> Right-pane CategoryDetailPage.
@immutable
class ParallelInsightsSelection {
  const ParallelInsightsSelection({
    required this.categoryId,
    required this.categoryName,
    required this.ledgerId,
    required this.scope,
    required this.type,
    this.directOnly = false,
    this.startDate,
    this.endDate,
    this.periodLabel,
    this.selectionKey,
    this.userSelected = false,
  });

  final int categoryId;
  final String categoryName;
  final int ledgerId;
  final String scope;
  final String type;
  final bool directOnly;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? periodLabel;
  final String? selectionKey;
  final bool userSelected;

  @override
  bool operator ==(Object other) =>
      other is ParallelInsightsSelection &&
      categoryId == other.categoryId &&
      categoryName == other.categoryName &&
      ledgerId == other.ledgerId &&
      scope == other.scope &&
      type == other.type &&
      directOnly == other.directOnly &&
      startDate == other.startDate &&
      endDate == other.endDate &&
      periodLabel == other.periodLabel &&
      selectionKey == other.selectionKey &&
      userSelected == other.userSelected;

  @override
  int get hashCode => Object.hash(
        categoryId,
        categoryName,
        ledgerId,
        scope,
        type,
        directOnly,
        startDate,
        endDate,
        periodLabel,
        selectionKey,
        userSelected,
      );
}

final parallelInsightsSelectionProvider =
    StateProvider<ParallelInsightsSelection?>((ref) => null);

/// Snapshot of an unsaved recording draft inside Tab 0's docked Right editor,
/// used to seamlessly carry unsaved input onto a single-pane route when folding
/// from unfolded/iPad width to a compact phone width.
@immutable
class ParallelRecordingDraft {
  const ParallelRecordingDraft({
    required this.kind,
    this.categoryId,
    this.category,
    this.amount,
    this.note,
    this.date,
    this.accountId,
    this.toAccountId,
    this.tagIds,
    this.excludeFromStats = false,
    this.excludeFromBudget = false,
    this.currencyCode,
    this.nativeAmount,
  });

  final String kind;
  final int? categoryId;
  final Category? category;
  final double? amount;
  final String? note;
  final DateTime? date;
  final int? accountId;
  final int? toAccountId;
  final List<int>? tagIds;
  final bool excludeFromStats;
  final bool excludeFromBudget;
  final String? currencyCode;
  final double? nativeAmount;
}

final parallelRecordingDraftProvider =
    StateProvider<ParallelRecordingDraft?>((ref) => null);

/// Tracks the top user-opened detail route per tab so folding from parallel to
/// single-pane can push the active sub-page cleanly onto the phone Navigator.
class ParallelDetailRouteRecord {
  const ParallelDetailRouteRecord({
    required this.tabIndex,
    required this.builder,
    this.selectionKey,
  });

  final int tabIndex;
  final WidgetBuilder builder;
  final String? selectionKey;
}

/// Manages per-tab Left & Right nested Navigators for [ParallelWorkspace].
class ParallelWorkspaceController extends ChangeNotifier {
  ParallelWorkspaceController({int tabCount = 4})
      : primaryNavigatorKeys = List.generate(
          tabCount,
          (i) => GlobalKey<NavigatorState>(debugLabel: 'parallel-left-$i'),
        ),
        secondaryNavigatorKeys = List.generate(
          tabCount,
          (i) => GlobalKey<NavigatorState>(debugLabel: 'parallel-right-$i'),
        ),
        _activeDetailRecords = List<ParallelDetailRouteRecord?>.filled(
          tabCount,
          null,
        );

  final List<GlobalKey<NavigatorState>> primaryNavigatorKeys;
  final List<GlobalKey<NavigatorState>> secondaryNavigatorKeys;
  final List<ParallelDetailRouteRecord?> _activeDetailRecords;

  int activeTabIndex = 0;

  ParallelDetailRouteRecord? detailRecordForTab(int tabIndex) {
    if (tabIndex < 0 || tabIndex >= _activeDetailRecords.length) return null;
    return _activeDetailRecords[tabIndex];
  }

  void clearDetailRecord(int tabIndex) {
    if (tabIndex < 0 || tabIndex >= _activeDetailRecords.length) return;
    if (_activeDetailRecords[tabIndex] != null) {
      _activeDetailRecords[tabIndex] = null;
      notifyListeners();
    }
  }

  Future<T?> openDetailInTab<T>({
    required int tabIndex,
    required WidgetBuilder builder,
    bool replaceRoot = true,
    String? selectionKey,
  }) {
    final nav = secondaryNavigatorKeys[tabIndex].currentState;
    if (nav == null) return Future<T?>.value(null);
    if (replaceRoot) {
      nav.popUntil((route) => route.isFirst);
    }
    _activeDetailRecords[tabIndex] = ParallelDetailRouteRecord(
      tabIndex: tabIndex,
      builder: builder,
      selectionKey: selectionKey,
    );
    notifyListeners();
    final future = nav.push<T>(MaterialPageRoute<T>(builder: builder));
    unawaited(future.whenComplete(() {
      final currentNav = secondaryNavigatorKeys[tabIndex].currentState;
      if (currentNav != null && !currentNav.canPop()) {
        clearDetailRecord(tabIndex);
      }
    }));
    return future;
  }

  void resetDetailToRoot(int tabIndex) {
    if (tabIndex < 0 || tabIndex >= secondaryNavigatorKeys.length) return;
    final nav = secondaryNavigatorKeys[tabIndex].currentState;
    nav?.popUntil((route) => route.isFirst);
    clearDetailRecord(tabIndex);
  }

  /// Handles system back in priority order:
  /// 1. Active tab's Right Navigator
  /// 2. Active tab's Left Navigator
  Future<bool> maybePopActiveTab(int tabIndex) async {
    if (tabIndex < 0 || tabIndex >= secondaryNavigatorKeys.length) {
      return false;
    }
    final rightNav = secondaryNavigatorKeys[tabIndex].currentState;
    if (rightNav != null && rightNav.canPop()) {
      final popped = await rightNav.maybePop();
      if (popped) {
        if (!rightNav.canPop()) {
          clearDetailRecord(tabIndex);
        }
        return true;
      }
    }
    final leftNav = primaryNavigatorKeys[tabIndex].currentState;
    if (leftNav != null && leftNav.canPop()) {
      return await leftNav.maybePop();
    }
    return false;
  }
}

/// Inherited coordinator exposed throughout the Parallel Pages workspace.
class ParallelWorkspaceScope extends InheritedWidget {
  const ParallelWorkspaceScope({
    super.key,
    required this.isParallel,
    required this.layout,
    required this.paneRole,
    required this.controller,
    required super.child,
  });

  final bool isParallel;
  final BeeParallelLayout layout;
  final ParallelPaneRole paneRole;
  final ParallelWorkspaceController controller;

  static ParallelWorkspaceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ParallelWorkspaceScope>();

  static ParallelWorkspaceScope? readOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ParallelWorkspaceScope>();

  static bool isParallelOf(BuildContext context) =>
      maybeOf(context)?.isParallel ?? false;

  static bool isPrimaryPaneOf(BuildContext context) {
    final scope = maybeOf(context);
    return (scope?.isParallel ?? false) &&
        scope?.paneRole == ParallelPaneRole.primary;
  }

  static bool isSecondaryPaneOf(BuildContext context) {
    final scope = maybeOf(context);
    return (scope?.isParallel ?? false) &&
        scope?.paneRole == ParallelPaneRole.secondary;
  }

  /// True when the page sits as the root route of the Right (secondary) pane
  /// and therefore should hide its leading BackButton.
  static bool shouldHideBackButton(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null || !scope.isParallel) return false;
    if (scope.paneRole != ParallelPaneRole.secondary) return false;
    return !(ModalRoute.of(context)?.canPop ?? false);
  }

  /// Opens a detail/sub-page in the Right pane when inside Parallel Workspace,
  /// or pushes onto the local Navigator on compact phones / folded outer screen.
  ///
  /// When invoked from inside the Right pane itself, defaults to pushing on top
  /// of the Right pane's navigation stack so nested flows (e.g. DataManagement ->
  /// CategoryManagePage) preserve full back-stack semantics.
  static Future<T?> openDetail<T>(
    BuildContext context,
    WidgetBuilder builder, {
    bool? replaceRoot,
    int? tabIndex,
    String? selectionKey,
  }) {
    final scope = readOf(context);
    if (scope == null || !scope.isParallel) {
      return Navigator.of(context)
          .push<T>(MaterialPageRoute<T>(builder: builder));
    }
    if (scope.paneRole == ParallelPaneRole.secondary &&
        tabIndex == null &&
        replaceRoot != true) {
      return Navigator.of(context)
          .push<T>(MaterialPageRoute<T>(builder: builder));
    }
    final targetTab = tabIndex ?? scope.controller.activeTabIndex;
    return scope.controller.openDetailInTab<T>(
      tabIndex: targetTab,
      builder: builder,
      replaceRoot: replaceRoot ?? true,
      selectionKey: selectionKey,
    );
  }

  /// Resets the Right pane for [tabIndex] (or active tab) back to its default
  /// docked root page (e.g. `记一笔` on Tab 0, `外观与显示` on Tab 3).
  static void resetDetailToRoot(BuildContext context, {int? tabIndex}) {
    final scope = readOf(context);
    if (scope == null || !scope.isParallel) return;
    scope.controller.resetDetailToRoot(
      tabIndex ?? scope.controller.activeTabIndex,
    );
  }

  @override
  bool updateShouldNotify(ParallelWorkspaceScope oldWidget) =>
      isParallel != oldWidget.isParallel ||
      layout != oldWidget.layout ||
      paneRole != oldWidget.paneRole ||
      controller != oldWidget.controller;
}

/// Top-level Parallel Pages shell:
/// `[Left Navigation Rail] + [Primary Rounded Pane] + [Gap/Hinge] + [Secondary Rounded Pane]`.
///
/// Each pane hosts an `IndexedStack` of per-tab nested [Navigator]s so:
/// - Switching tabs preserves scroll positions, detail stacks, and recording drafts.
/// - Sheets, dialogs, and pickers opened from either pane stay strictly inside
///   that pane's Navigator without crossing the middle gap or foldable hinge.
/// - Both panes receive accurate pane-sized [MediaQuery] with zero duplicated
///   outer status/home/hardware-strip padding.
class ParallelWorkspace extends ConsumerWidget {
  const ParallelWorkspace({
    super.key,
    required this.layout,
    required this.currentIndex,
    required this.controller,
    required this.rail,
    required this.primaryPages,
    required this.secondaryRoots,
  }) : assert(primaryPages.length == secondaryRoots.length);

  final BeeParallelLayout layout;
  final int currentIndex;
  final ParallelWorkspaceController controller;
  final Widget rail;
  final List<Widget> primaryPages;
  final List<Widget> secondaryRoots;

  static const double paneCornerRadius = 20;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    controller.activeTabIndex = currentIndex;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cards = BeeCardTheme.of(context);
    final outerBackdrop = isDark
        ? Color.lerp(cards.canvas, Colors.black, 0.28)!
        : Color.lerp(cards.canvas, const Color(0xFFE7E2D8), 0.36)!;

    Widget buildPaneFrame({
      required Key frameKey,
      required ParallelPaneRole role,
      required double width,
      required double height,
      required List<GlobalKey<NavigatorState>> navKeys,
      required List<Widget> pages,
      Rect? subScreen,
    }) {
      final parentMedia = MediaQuery.of(context);
      final baseMedia = subScreen != null
          ? parentMedia.removeDisplayFeatures(subScreen)
          : parentMedia;
      // Outer SafeArea / physical bounds already cleared system bars and
      // iPhone Duo's right hardware strip. Adjust bottom viewInsets by the
      // distance between the pane's bottom edge and the window's bottom edge so
      // inner Scaffolds & TransactionEditorPage detect the IME accurately.
      final paneBottomOffset = subScreen != null
          ? math.max(0.0, parentMedia.size.height - subScreen.bottom)
          : parentMedia.viewPadding.bottom + layout.outerInset;
      final adjustedBottomInset =
          math.max(0.0, parentMedia.viewInsets.bottom - paneBottomOffset);
      final paneMedia = baseMedia.copyWith(
        size: Size(width, height),
        padding: EdgeInsets.zero,
        viewPadding: EdgeInsets.zero,
        viewInsets: parentMedia.viewInsets.copyWith(
          bottom: adjustedBottomInset,
        ),
      );
      final windowScope = BeeWindowScope.maybeOf(context);
      final borderColor = isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.06);

      return Container(
        key: frameKey,
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: cards.canvas,
          borderRadius: BorderRadius.circular(paneCornerRadius),
          border: Border.all(color: borderColor, width: 0.8),
          boxShadow: isDark
              ? const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x121C1917),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: MediaQuery(
          data: paneMedia,
          child: BeeWindowScope(
            layout: windowScope?.layout ?? BeeWindowScope.layoutOf(context),
            config: windowScope?.config ?? BeeWindowScope.configOf(context),
            lastPointerPosition: windowScope?.lastPointerPosition,
            insidePane: true,
            child: ParallelWorkspaceScope(
              isParallel: true,
              layout: layout,
              paneRole: role,
              controller: controller,
              child: IndexedStack(
                index: currentIndex,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    TickerMode(
                      enabled: i == currentIndex,
                      child: HeroControllerScope.none(
                        // Isolate each nested Navigator in its own semantics
                        // boundary so its route ModalBarrier's BlockSemantics
                        // never hides the Left Navigation Rail or sibling pane
                        // from VoiceOver / TalkBack / accessibility tools.
                        child: Semantics(
                          container: true,
                          explicitChildNodes: true,
                          child: Navigator(
                            key: navKeys[i],
                            onGenerateRoute: (_) => MaterialPageRoute<void>(
                              builder: (_) => pages[i],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (layout.physicalSplit &&
        layout.railBounds != null &&
        layout.primaryBounds != null &&
        layout.secondaryBounds != null) {
      final railRect = layout.railBounds!;
      final pRect = layout.primaryBounds!;
      final sRect = layout.secondaryBounds!;
      return ColoredBox(
        key: const ValueKey('parallel-workspace-physical'),
        color: outerBackdrop,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fromRect(
              rect: railRect,
              child: rail,
            ),
            Positioned.fromRect(
              rect: pRect,
              child: buildPaneFrame(
                frameKey: const ValueKey('parallel-primary-pane'),
                role: ParallelPaneRole.primary,
                width: pRect.width,
                height: pRect.height,
                navKeys: controller.primaryNavigatorKeys,
                pages: primaryPages,
                subScreen: pRect,
              ),
            ),
            Positioned.fromRect(
              rect: sRect,
              child: buildPaneFrame(
                frameKey: const ValueKey('parallel-secondary-pane'),
                role: ParallelPaneRole.secondary,
                width: sRect.width,
                height: sRect.height,
                navKeys: controller.secondaryNavigatorKeys,
                pages: secondaryRoots,
                subScreen: sRect,
              ),
            ),
          ],
        ),
      );
    }

    return ColoredBox(
      key: const ValueKey('parallel-workspace-continuous'),
      color: outerBackdrop,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: layout.maxTotalWidth),
            child: Padding(
              padding: EdgeInsets.all(layout.outerInset),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight;
                  final totalW = constraints.maxWidth;
                  final railW = layout.railWidth;
                  final gap = layout.paneGap;
                  final panesAvail =
                      (totalW - railW - gap * 2).clamp(0.0, totalW);
                  final leftW = layout.primaryWidth
                      .clamp(0.0, panesAvail);
                  final rightW = (panesAvail - leftW).clamp(0.0, panesAvail);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: railW, child: rail),
                      SizedBox(width: gap),
                      buildPaneFrame(
                        frameKey: const ValueKey('parallel-primary-pane'),
                        role: ParallelPaneRole.primary,
                        width: leftW,
                        height: height,
                        navKeys: controller.primaryNavigatorKeys,
                        pages: primaryPages,
                      ),
                      SizedBox(width: gap),
                      buildPaneFrame(
                        frameKey: const ValueKey('parallel-secondary-pane'),
                        role: ParallelPaneRole.secondary,
                        width: rightW,
                        height: height,
                        navKeys: controller.secondaryNavigatorKeys,
                        pages: secondaryRoots,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle highlight helper for Left-pane items currently shown in Right pane.
Color parallelSelectedTileColor(BuildContext context) {
  final primary = Theme.of(context).colorScheme.primary;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return primary.withValues(alpha: isDark ? 0.16 : 0.10);
}
