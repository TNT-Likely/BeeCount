import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:beecount/app.dart';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/shared/navigation/ledger_tab_bar.dart';
import 'package:beecount/pages/shared/navigation/parallel_workspace.dart';
import 'package:beecount/pages/shared/scaffold/widgets/page_scaffold.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/avatar_providers.dart';
import 'package:beecount/services/platform/app_link_service.dart';
import 'package:beecount/styles/header_skins.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visibility_detector/visibility_detector.dart';

const _verticalHinge = DisplayFeature(
  bounds: Rect.fromLTRB(410, 0, 430, 760),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.unknown,
);

List<Override> _defaultOverrides({
  bool skinsEnabled = false,
  String headerSkin = kHeaderSkinNone,
}) =>
    [
      headerSkinsEnabledProvider.overrideWith((_) => skinsEnabled),
      headerSkinProvider.overrideWith((_) => headerSkin),
      skinAnimationEnabledProvider.overrideWith((_) => false),
      avatarPathProvider.overrideWith((_) async => null),
    ];

Widget _wrapApp(
  Widget home, {
  Locale locale = const Locale('zh'),
  Brightness brightness = Brightness.light,
  List<DisplayFeature> displayFeatures = const [],
  bool skinsEnabled = false,
  String headerSkin = kHeaderSkinNone,
}) {
  final theme = ThemeData(
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xfff8cc15),
      brightness: brightness,
    ),
    extensions: [BeeCardTheme.fromBrightness(brightness)],
  );
  return ProviderScope(
    overrides: _defaultOverrides(
      skinsEnabled: skinsEnabled,
      headerSkin: headerSkin,
    ),
    child: MaterialApp(
      theme: theme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final mq = MediaQuery.of(context).copyWith(
          displayFeatures: displayFeatures,
        );
        return MediaQuery(
          data: mq,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: home,
    ),
  );
}

class _TestWorkspaceHarness extends ConsumerStatefulWidget {
  const _TestWorkspaceHarness({
    required this.controller,
    required this.primaryPages,
    required this.secondaryRoots,
  });

  final ParallelWorkspaceController controller;
  final List<Widget> primaryPages;
  final List<Widget> secondaryRoots;

  @override
  ConsumerState<_TestWorkspaceHarness> createState() =>
      _TestWorkspaceHarnessState();
}

class _TestWorkspaceHarnessState extends ConsumerState<_TestWorkspaceHarness> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final windowLayout = BeeWindowLayout.resolve(
      windowSize: mq.size,
      displayFeatures: mq.displayFeatures,
      viewPadding: mq.viewPadding,
      viewInsets: mq.viewInsets,
      textDirection: Directionality.of(context),
    );
    final layout = windowLayout.resolveParallelLayout();
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerSkin = headerSkinById(ref.watch(displayHeaderSkinProvider));
    final primaryColor =
        headerSkin?.boundPrimary ?? Theme.of(context).colorScheme.primary;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: ParallelWorkspace(
        layout: layout,
        currentIndex: _currentIndex,
        controller: widget.controller,
        primaryBottomBar: LedgerTabBar(
          currentIndex: _currentIndex,
          primaryColor: primaryColor,
          isDark: isDark,
          bottomPadding: 0,
          l10n: l10n,
          skin: headerSkin,
          onTabTap: (idx) => setState(() => _currentIndex = idx),
        ),
        primaryPages: widget.primaryPages,
        secondaryRoots: widget.secondaryRoots,
      ),
    );
  }
}

class _StatefulPrimaryTab extends StatefulWidget {
  const _StatefulPrimaryTab({
    required this.tabIndex,
    this.onOpenDetail1,
    this.onOpenDetail2,
  });

  final int tabIndex;
  final void Function(BuildContext context)? onOpenDetail1;
  final void Function(BuildContext context)? onOpenDetail2;

  @override
  State<_StatefulPrimaryTab> createState() => _StatefulPrimaryTabState();
}

class _StatefulPrimaryTabState extends State<_StatefulPrimaryTab> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    final hideBack = ParallelWorkspaceScope.shouldHideBackButton(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('left-tab-${widget.tabIndex}'),
                Text('left-counter-${widget.tabIndex}:$_counter'),
                Text('left-hide-back-${widget.tabIndex}:$hideBack'),
                TextButton(
                  key: ValueKey('left-inc-${widget.tabIndex}'),
                  onPressed: () => setState(() => _counter++),
                  child: const Text('inc'),
                ),
                TextButton(
                  key: ValueKey('left-open-1-${widget.tabIndex}'),
                  onPressed: () => widget.onOpenDetail1?.call(context),
                  child: const Text('open-1'),
                ),
                TextButton(
                  key: ValueKey('left-open-2-${widget.tabIndex}'),
                  onPressed: () => widget.onOpenDetail2?.call(context),
                  child: const Text('open-2'),
                ),
                TextButton(
                  key: ValueKey('left-push-local-${widget.tabIndex}'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        body: Center(
                          child: Text('left-sub-${widget.tabIndex}'),
                        ),
                      ),
                    ),
                  ),
                  child: const Text('push-local'),
                ),
                TextButton(
                  key: ValueKey('left-bee-sheet-${widget.tabIndex}'),
                  onPressed: () => showBeeSheet<void>(
                    context,
                    title: '左侧 BeeSheet',
                    child: const SizedBox(
                      height: 120,
                      child: Center(child: Text('左侧 BeeSheet 内容')),
                    ),
                  ),
                  child: const Text('open-bee-sheet'),
                ),
                TextButton(
                  key: ValueKey('left-modal-sheet-${widget.tabIndex}'),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const SizedBox(
                      key: ValueKey('left-raw-modal-sheet'),
                      height: 140,
                      child: Center(child: Text('左侧 ModalSheet')),
                    ),
                  ),
                  child: const Text('open-modal-sheet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryRootTab extends StatelessWidget {
  const _SecondaryRootTab({required this.tabIndex});

  final int tabIndex;

  @override
  Widget build(BuildContext context) {
    final hideBack = ParallelWorkspaceScope.shouldHideBackButton(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('right-root-$tabIndex'),
            Text('right-root-hide-back-$tabIndex:$hideBack'),
            TextButton(
              key: ValueKey('right-bee-sheet-$tabIndex'),
              onPressed: () => showBeeSheet<void>(
                context,
                title: '右侧 BeeSheet',
                child: const SizedBox(
                  height: 120,
                  child: Center(child: Text('右侧 BeeSheet 内容')),
                ),
              ),
              child: const Text('open-right-bee-sheet'),
            ),
            TextButton(
              key: ValueKey('right-modal-sheet-$tabIndex'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => const SizedBox(
                  key: ValueKey('right-raw-modal-sheet'),
                  height: 140,
                  child: Center(child: Text('右侧 ModalSheet')),
                ),
              ),
              child: const Text('open-right-modal-sheet'),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _detailPage(String label, {String? nestedLabel}) {
  return Builder(
    builder: (context) {
      final hideBack = ParallelWorkspaceScope.shouldHideBackButton(context);
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              Text('$label-hide-back:$hideBack'),
              if (nestedLabel != null)
                TextButton(
                  key: ValueKey('push-$nestedLabel'),
                  onPressed: () => ParallelWorkspaceScope.openDetail<void>(
                    context,
                    (_) => _detailPage(nestedLabel),
                  ),
                  child: Text('open-$nestedLabel'),
                ),
            ],
          ),
        ),
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ParallelWorkspace layout & geometry', () {
    testWidgets(
        'renders exact 50:50 panes (587dp) on iPad landscape (1210x834) with LedgerTabBar & primaryOverlay strictly inside Left pane',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      late Size primaryMediaSize;
      late Size secondaryMediaSize;
      late EdgeInsets primaryMediaPadding;
      late EdgeInsets secondaryMediaPadding;
      late bool primaryIsPrimary;
      late bool primaryIsSecondary;
      late bool secondaryIsPrimary;
      late bool secondaryIsSecondary;

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages: List.generate(
            4,
            (i) => i == 0
                ? Builder(builder: (ctx) {
                    primaryMediaSize = MediaQuery.sizeOf(ctx);
                    primaryMediaPadding = MediaQuery.paddingOf(ctx);
                    primaryIsPrimary =
                        ParallelWorkspaceScope.isPrimaryPaneOf(ctx);
                    primaryIsSecondary =
                        ParallelWorkspaceScope.isSecondaryPaneOf(ctx);
                    return const Scaffold(
                      backgroundColor: Colors.transparent,
                      body: Center(child: Text('primary-0')),
                    );
                  })
                : Scaffold(body: Center(child: Text('primary-$i'))),
          ),
          secondaryRoots: List.generate(
            4,
            (i) => i == 0
                ? Builder(builder: (ctx) {
                    secondaryMediaSize = MediaQuery.sizeOf(ctx);
                    secondaryMediaPadding = MediaQuery.paddingOf(ctx);
                    secondaryIsPrimary =
                        ParallelWorkspaceScope.isPrimaryPaneOf(ctx);
                    secondaryIsSecondary =
                        ParallelWorkspaceScope.isSecondaryPaneOf(ctx);
                    return const Scaffold(
                      backgroundColor: Colors.transparent,
                      body: Center(child: Text('secondary-0')),
                    );
                  })
                : Scaffold(body: Center(child: Text('secondary-$i'))),
          ),
        ),
      ));
      await t.pumpAndSettle();

      final primaryFinder = find.byKey(const ValueKey('parallel-primary-pane'));
      final secondaryFinder =
          find.byKey(const ValueKey('parallel-secondary-pane'));

      expect(
        find.byKey(const ValueKey('parallel-workspace-continuous')),
        findsOneWidget,
      );
      expect(primaryFinder, findsOneWidget);
      expect(secondaryFinder, findsOneWidget);

      final primaryRect = t.getRect(primaryFinder);
      final secondaryRect = t.getRect(secondaryFinder);
      final tabBarFinder = find.byType(LedgerTabBar);
      expect(tabBarFinder, findsOneWidget);
      expect(
        find.descendant(of: primaryFinder, matching: tabBarFinder),
        findsOneWidget,
      );
      expect(
        find.descendant(of: secondaryFinder, matching: tabBarFinder),
        findsNothing,
      );

      final tabBarRect = t.getRect(tabBarFinder);

      expect(primaryRect.width, closeTo(587, 0.01));
      expect(secondaryRect.width, closeTo(587, 0.01));
      expect(primaryRect.left, closeTo(12, 0.01));
      expect(secondaryRect.left - primaryRect.right, closeTo(12, 0.01));
      expect(secondaryRect.right, closeTo(1210 - 12, 0.01));
      expect(primaryRect.height, closeTo(secondaryRect.height, 0.01));

      // LedgerTabBar stays strictly inside Left pane and never crosses into Right pane.
      expect(tabBarRect.left, greaterThanOrEqualTo(primaryRect.left - 0.5));
      expect(tabBarRect.right, lessThanOrEqualTo(primaryRect.right + 0.5));
      expect(tabBarRect.top, greaterThanOrEqualTo(primaryRect.top - 0.5));
      expect(tabBarRect.bottom, lessThanOrEqualTo(primaryRect.bottom + 0.5));
      expect(tabBarRect.overlaps(secondaryRect), isFalse);

      // Pane-local primaryOverlayKey stays confined inside Left pane.
      expect(controller.primaryOverlayKey.currentState, isNotNull);
      final overlayRect = t.getRect(find.byKey(controller.primaryOverlayKey));
      expect(overlayRect.left, greaterThanOrEqualTo(primaryRect.left - 0.5));
      expect(overlayRect.right, lessThanOrEqualTo(primaryRect.right + 0.5));
      expect(overlayRect.overlaps(secondaryRect), isFalse);

      expect(primaryMediaSize.width, closeTo(587, 0.5));
      expect(secondaryMediaSize.width, closeTo(587, 0.5));
      // Left pane clears outer safe insets (top/left/right == 0) while its
      // internal extendBody Scaffold reserves bottom padding for LedgerTabBar.
      expect(primaryMediaPadding.top, 0);
      expect(primaryMediaPadding.left, 0);
      expect(primaryMediaPadding.right, 0);
      expect(primaryMediaPadding.bottom, greaterThan(0));
      // Right pane has no bottom bar, so all MediaQuery padding is zero.
      expect(secondaryMediaPadding, EdgeInsets.zero);
      expect(primaryIsPrimary, isTrue);
      expect(primaryIsSecondary, isFalse);
      expect(secondaryIsPrimary, isFalse);
      expect(secondaryIsSecondary, isTrue);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'renders exact 50:50 panes (438.5dp) clearing 44dp right safe area on unfolded iPhone Duo (951x669)',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(951, 669);
      t.view.padding = const FakeViewPadding(right: 44);
      t.view.viewPadding = const FakeViewPadding(right: 44);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPadding);
      addTearDown(t.view.resetViewPadding);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages:
              List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots:
              List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('parallel-workspace-continuous')),
        findsOneWidget,
      );
      final primaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-primary-pane')));
      final secondaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-secondary-pane')));
      final tabBarRect = t.getRect(find.byType(LedgerTabBar));

      expect(primaryRect.width, closeTo(438.5, 0.01));
      expect(secondaryRect.width, closeTo(438.5, 0.01));
      expect(primaryRect.right, lessThan(secondaryRect.left));
      expect(
        secondaryRect.right,
        lessThanOrEqualTo(907),
        reason: 'Right pane must clear the 44dp right hardware status bar',
      );
      expect(tabBarRect.left, greaterThanOrEqualTo(primaryRect.left - 0.5));
      expect(tabBarRect.right, lessThanOrEqualTo(primaryRect.right + 0.5));
      expect(tabBarRect.overlaps(secondaryRect), isFalse);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'renders parallel-workspace-physical on vertical-hinge foldable (840x760) with both panes & LedgerTabBar strictly clear of hinge',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(840, 760);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages:
              List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots:
              List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
        displayFeatures: const [_verticalHinge],
      ));
      await t.pumpAndSettle();

      final primaryFinder = find.byKey(const ValueKey('parallel-primary-pane'));
      final secondaryFinder =
          find.byKey(const ValueKey('parallel-secondary-pane'));

      expect(
        find.byKey(const ValueKey('parallel-workspace-physical')),
        findsOneWidget,
      );
      final primaryRect = t.getRect(primaryFinder);
      final secondaryRect = t.getRect(secondaryFinder);
      final tabBarFinder = find.byType(LedgerTabBar);
      final tabBarRect = t.getRect(tabBarFinder);

      expect(primaryRect.overlaps(_verticalHinge.bounds), isFalse);
      expect(secondaryRect.overlaps(_verticalHinge.bounds), isFalse);
      expect(primaryRect.overlaps(secondaryRect), isFalse);
      expect(primaryRect.right, lessThanOrEqualTo(410 - 8));
      expect(secondaryRect.left, greaterThanOrEqualTo(430 + 8));

      expect(
        find.descendant(of: primaryFinder, matching: tabBarFinder),
        findsOneWidget,
      );
      expect(
        find.descendant(of: secondaryFinder, matching: tabBarFinder),
        findsNothing,
      );
      expect(tabBarRect.left, greaterThanOrEqualTo(primaryRect.left - 0.5));
      expect(tabBarRect.right, lessThanOrEqualTo(primaryRect.right + 0.5));
      expect(tabBarRect.overlaps(_verticalHinge.bounds), isFalse);
      expect(tabBarRect.overlaps(secondaryRect), isFalse);
      expect(t.takeException(), isNull);
    });
  });

  group('Unified single HeaderSkin backdrop', () {
    testWidgets(
        'renders parallel-unified-skin-backdrop once with exactly 1 HeaderSkinPageArtwork even when both Left and Right panes use V4PageScaffold',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages: const [
            V4PageScaffold(
              locallyComposedSkin: true,
              body: Center(child: Text('Left Skinned Home')),
            ),
            V4PageScaffold(
              body: Center(child: Text('Left Skinned Insights')),
            ),
            V4PageScaffold(
              body: Center(child: Text('Left Skinned Assets')),
            ),
            V4PageScaffold(
              profileHeaderSkin: true,
              body: Center(child: Text('Left Skinned Mine')),
            ),
          ],
          secondaryRoots: const [
            V4PageScaffold(
              body: Center(child: Text('Right Skinned Record')),
            ),
            V4PageScaffold(
              body: Center(child: Text('Right Skinned Category')),
            ),
            V4PageScaffold(
              body: Center(child: Text('Right Skinned Account')),
            ),
            V4PageScaffold(
              body: Center(child: Text('Right Skinned Appearance')),
            ),
          ],
        ),
        skinsEnabled: true,
        headerSkin: 'anniversary',
      ));
      await t.pumpAndSettle();

      final backdropFinder =
          find.byKey(const ValueKey('parallel-unified-skin-backdrop'));
      expect(backdropFinder, findsOneWidget);

      final backdropRect = t.getRect(backdropFinder);
      expect(backdropRect.width, closeTo(1210, 0.01));
      expect(backdropRect.height, closeTo(834, 0.01));

      // Exactly 1 HeaderSkinPageArtwork in the entire widget tree — painted by
      // the outer unified backdrop, NOT duplicated by V4PageScaffold in either pane.
      expect(find.byType(HeaderSkinPageArtwork), findsOneWidget);
      expect(
        find.descendant(
          of: backdropFinder,
          matching: find.byType(HeaderSkinPageArtwork),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('parallel-primary-pane')),
          matching: find.byType(HeaderSkinPageArtwork),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('parallel-secondary-pane')),
          matching: find.byType(HeaderSkinPageArtwork),
        ),
        findsNothing,
      );
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'V4PageScaffold still paints HeaderSkinPageArtwork outside ParallelWorkspace',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(393, 852);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await t.pumpWidget(_wrapApp(
        const V4PageScaffold(
          locallyComposedSkin: true,
          body: Center(child: Text('Compact Phone Home')),
        ),
        skinsEnabled: true,
        headerSkin: 'anniversary',
      ));
      await t.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('parallel-unified-skin-backdrop')),
        findsNothing,
      );
      expect(find.byType(HeaderSkinPageArtwork), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('Semantics boundary', () {
    testWidgets(
        'keeps Left pane content, Left LedgerTabBar tabs, and Right pane content simultaneously reachable in semantics tree',
        (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1210, 834);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final controller = ParallelWorkspaceController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(_wrapApp(_TestWorkspaceHarness(
          controller: controller,
          primaryPages: const [
            Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(child: Text('Left Home Content')),
            ),
            SizedBox.shrink(),
            SizedBox.shrink(),
            SizedBox.shrink(),
          ],
          secondaryRoots: const [
            Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(child: Text('Right Record Content')),
            ),
            SizedBox.shrink(),
            SizedBox.shrink(),
            SizedBox.shrink(),
          ],
        )));
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('明细'), findsOneWidget);
        expect(find.bySemanticsLabel('洞察'), findsOneWidget);
        expect(find.bySemanticsLabel('资产'), findsOneWidget);
        expect(find.bySemanticsLabel('我的'), findsOneWidget);
        expect(find.bySemanticsLabel('Left Home Content'), findsOneWidget);
        expect(find.bySemanticsLabel('Right Record Content'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });
  });

  group('ParallelWorkspaceScope & ParallelWorkspaceController navigation', () {
    testWidgets(
        'openDetail from Left pushes onto Right Navigator while keeping Left mounted, replaceRoot replaces instead of stacking, and Right-originated openDetail pushes deeper',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages: List.generate(
            4,
            (i) => _StatefulPrimaryTab(
              tabIndex: i,
              onOpenDetail1: (ctx) => ParallelWorkspaceScope.openDetail<void>(
                ctx,
                (_) => _detailPage('detail-1-tab-$i'),
                replaceRoot: true,
                selectionKey: 'd1-$i',
              ),
              onOpenDetail2: (ctx) => ParallelWorkspaceScope.openDetail<void>(
                ctx,
                (_) => _detailPage(
                  'detail-2-tab-$i',
                  nestedLabel: 'nested-3-tab-$i',
                ),
                replaceRoot: true,
                selectionKey: 'd2-$i',
              ),
            ),
          ),
          secondaryRoots:
              List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      // Verify initial Right root & shouldHideBackButton semantics.
      expect(find.text('left-tab-0'), findsOneWidget);
      expect(find.text('right-root-0'), findsOneWidget);
      expect(find.text('right-root-hide-back-0:true'), findsOneWidget);
      expect(find.text('left-hide-back-0:false'), findsOneWidget);

      // Mutate Left pane local state to confirm Left stays mounted across openDetail.
      await t.tap(find.byKey(const ValueKey('left-inc-0')));
      await t.tap(find.byKey(const ValueKey('left-inc-0')));
      await t.pumpAndSettle();
      expect(find.text('left-counter-0:2'), findsOneWidget);

      // Open Detail 1 from Left pane -> pushed on Right Navigator, Left stays intact.
      await t.tap(find.byKey(const ValueKey('left-open-1-0')));
      await t.pumpAndSettle();
      expect(find.text('left-counter-0:2'), findsOneWidget);
      expect(find.text('detail-1-tab-0'), findsOneWidget);
      expect(find.text('detail-1-tab-0-hide-back:false'), findsOneWidget);
      expect(controller.detailRecordForTab(0)?.selectionKey, 'd1-0');

      // Open Detail 2 from Left pane with replaceRoot: true -> replaces Detail 1.
      await t.tap(find.byKey(const ValueKey('left-open-2-0')));
      await t.pumpAndSettle();
      expect(find.text('left-counter-0:2'), findsOneWidget);
      expect(find.text('detail-2-tab-0'), findsOneWidget);
      expect(find.text('detail-1-tab-0'), findsNothing);
      expect(find.text('detail-2-tab-0-hide-back:false'), findsOneWidget);
      expect(controller.detailRecordForTab(0)?.selectionKey, 'd2-0');

      // Open Nested 3 from INSIDE Right pane -> pushes deeper onto Right Navigator.
      await t.tap(find.byKey(const ValueKey('push-nested-3-tab-0')));
      await t.pumpAndSettle();
      expect(find.text('nested-3-tab-0'), findsOneWidget);
      expect(find.text('nested-3-tab-0-hide-back:false'), findsOneWidget);
      expect(find.text('left-counter-0:2'), findsOneWidget);

      // First pop returns from Nested 3 -> Detail 2 (NOT root).
      expect(await controller.maybePopActiveTab(0), isTrue);
      await t.pumpAndSettle();
      expect(find.text('detail-2-tab-0'), findsOneWidget);
      expect(find.text('nested-3-tab-0'), findsNothing);

      // Second pop returns directly from Detail 2 -> Right root (Detail 1 was replaced, not stacked).
      expect(await controller.maybePopActiveTab(0), isTrue);
      await t.pumpAndSettle();
      expect(find.text('right-root-0'), findsOneWidget);
      expect(find.text('detail-1-tab-0'), findsNothing);
      expect(find.text('detail-2-tab-0'), findsNothing);
      expect(controller.detailRecordForTab(0), isNull);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'maybePopActiveTab pops Right Navigator first, then Left Navigator, then returns false',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages: List.generate(
            4,
            (i) => _StatefulPrimaryTab(
              tabIndex: i,
              onOpenDetail1: (ctx) => ParallelWorkspaceScope.openDetail<void>(
                ctx,
                (_) => _detailPage('right-pushed-$i'),
              ),
            ),
          ),
          secondaryRoots:
              List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      // Push on Right AND push on Left.
      await t.tap(find.byKey(const ValueKey('left-open-1-0')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('left-push-local-0')));
      await t.pumpAndSettle();
      expect(find.text('right-pushed-0'), findsOneWidget);
      expect(find.text('left-sub-0'), findsOneWidget);

      // 1st back: pops Right Navigator first, Left subpage remains.
      expect(await controller.maybePopActiveTab(0), isTrue);
      await t.pumpAndSettle();
      expect(find.text('right-root-0'), findsOneWidget);
      expect(find.text('left-sub-0'), findsOneWidget);

      // 2nd back: pops Left Navigator back to Left root.
      expect(await controller.maybePopActiveTab(0), isTrue);
      await t.pumpAndSettle();
      expect(find.text('left-tab-0'), findsOneWidget);
      expect(find.text('left-sub-0'), findsNothing);

      // 3rd back: both at root -> returns false.
      expect(await controller.maybePopActiveTab(0), isFalse);
      expect(await controller.maybePopActiveTab(-1), isFalse);
      expect(await controller.maybePopActiveTab(99), isFalse);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'switching tabs via LedgerTabBar preserves each tab Right Navigator stack independently',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages: List.generate(
            4,
            (i) => _StatefulPrimaryTab(
              tabIndex: i,
              onOpenDetail1: (ctx) => ParallelWorkspaceScope.openDetail<void>(
                ctx,
                (_) => _detailPage('detail-for-tab-$i'),
              ),
            ),
          ),
          secondaryRoots:
              List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      final tabBarFinder = find.byType(LedgerTabBar);

      // Tab 0: increment Left counter and open Tab 0 detail on Right.
      await t.tap(find.byKey(const ValueKey('left-inc-0')));
      await t.tap(find.byKey(const ValueKey('left-open-1-0')));
      await t.pumpAndSettle();
      expect(find.text('detail-for-tab-0'), findsOneWidget);
      expect(find.text('left-counter-0:1'), findsOneWidget);

      // Switch to Tab 1 via Left LedgerTabBar -> Tab 1 shows its own Left & Right root.
      await t.tap(find.descendant(of: tabBarFinder, matching: find.text('洞察')));
      await t.pumpAndSettle();
      expect(find.text('left-tab-1'), findsOneWidget);
      expect(find.text('right-root-1'), findsOneWidget);

      // Open Tab 1 detail on Right.
      await t.tap(find.byKey(const ValueKey('left-open-1-1')));
      await t.pumpAndSettle();
      expect(find.text('detail-for-tab-1'), findsOneWidget);

      // Switch back to Tab 0 -> Tab 0 still displays its Right detail & Left counter.
      await t.tap(find.descendant(of: tabBarFinder, matching: find.text('明细')));
      await t.pumpAndSettle();
      expect(find.text('left-counter-0:1'), findsOneWidget);
      expect(find.text('detail-for-tab-0'), findsOneWidget);

      // Reset Tab 0 back to root and verify Tab 1's Right stack is untouched.
      controller.resetDetailToRoot(0);
      await t.pumpAndSettle();
      expect(find.text('right-root-0'), findsOneWidget);

      await t.tap(find.descendant(of: tabBarFinder, matching: find.text('洞察')));
      await t.pumpAndSettle();
      expect(find.text('detail-for-tab-1'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'shouldHideBackButton is false outside ParallelWorkspace', (t) async {
      late bool hideBackOutside;
      await t.pumpWidget(_wrapApp(
        Builder(
          builder: (ctx) {
            hideBackOutside = ParallelWorkspaceScope.shouldHideBackButton(ctx);
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ));
      await t.pumpAndSettle();
      expect(hideBackOutside, isFalse);
    });
  });

  testWidgets('右栏子页的确认弹窗由本栏关闭，保留原页面并返回操作结果', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1210, 834);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final controller = ParallelWorkspaceController();
    addTearDown(controller.dispose);
    await t.pumpWidget(_wrapApp(
      _TestWorkspaceHarness(
        controller: controller,
        primaryPages: List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
        secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
      ),
    ));
    await t.pumpAndSettle();
    final right = Navigator.of(t.element(find.text('right-root-0')));
    right.push(MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('分类管理')),
    ));
    await t.pumpAndSettle();
    final page = find.text('分类管理');
    final result = showBeeConfirm(t.element(page),
        title: '分类工具', message: '分享分类', confirmLabel: '确认', cancelLabel: '取消');
    await t.pumpAndSettle();
    expect(Navigator.of(t.element(find.byType(BeeDialog))), same(right));
    await t.tap(find.text('确认'));
    await t.pumpAndSettle();
    expect(find.byType(BeeDialog), findsNothing);
    expect(page, findsOneWidget);
    expect(await result, isTrue);
  });

  group('Pane-local bottom sheets (showBeeSheet & showModalBottomSheet)', () {
    testWidgets(
        'sheets opened from Left pane stay strictly inside parallel-primary-pane',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages:
              List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots:
              List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      final primaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-primary-pane')));
      final secondaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-secondary-pane')));

      // 1. showBeeSheet from Left pane
      await t.tap(find.byKey(const ValueKey('left-bee-sheet-0')));
      await t.pumpAndSettle();
      final beeSheetRect = t.getRect(find.byType(BeeSheet));
      expect(beeSheetRect.left, greaterThanOrEqualTo(primaryRect.left - 0.5));
      expect(beeSheetRect.right, lessThanOrEqualTo(primaryRect.right + 0.5));
      expect(beeSheetRect.top, greaterThanOrEqualTo(primaryRect.top - 0.5));
      expect(beeSheetRect.bottom, lessThanOrEqualTo(primaryRect.bottom + 0.5));
      expect(beeSheetRect.overlaps(secondaryRect), isFalse);
      Navigator.of(t.element(find.byType(BeeSheet))).pop();
      await t.pumpAndSettle();

      // 2. showModalBottomSheet from Left pane
      await t.tap(find.byKey(const ValueKey('left-modal-sheet-0')));
      await t.pumpAndSettle();
      final modalRect =
          t.getRect(find.byKey(const ValueKey('left-raw-modal-sheet')));
      expect(modalRect.left, greaterThanOrEqualTo(primaryRect.left - 0.5));
      expect(modalRect.right, lessThanOrEqualTo(primaryRect.right + 0.5));
      expect(modalRect.top, greaterThanOrEqualTo(primaryRect.top - 0.5));
      expect(modalRect.bottom, lessThanOrEqualTo(primaryRect.bottom + 0.5));
      expect(modalRect.overlaps(secondaryRect), isFalse);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'sheets opened from Right pane stay strictly inside parallel-secondary-pane',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final controller = ParallelWorkspaceController();
      addTearDown(controller.dispose);

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages:
              List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots:
              List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      final primaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-primary-pane')));
      final secondaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-secondary-pane')));

      // 1. showBeeSheet from Right pane
      await t.tap(find.byKey(const ValueKey('right-bee-sheet-0')));
      await t.pumpAndSettle();
      final beeSheetRect = t.getRect(find.byType(BeeSheet));
      expect(beeSheetRect.left, greaterThanOrEqualTo(secondaryRect.left - 0.5));
      expect(beeSheetRect.right, lessThanOrEqualTo(secondaryRect.right + 0.5));
      expect(beeSheetRect.top, greaterThanOrEqualTo(secondaryRect.top - 0.5));
      expect(
          beeSheetRect.bottom, lessThanOrEqualTo(secondaryRect.bottom + 0.5));
      expect(beeSheetRect.overlaps(primaryRect), isFalse);
      Navigator.of(t.element(find.byType(BeeSheet))).pop();
      await t.pumpAndSettle();

      // 2. showModalBottomSheet from Right pane
      await t.tap(find.byKey(const ValueKey('right-modal-sheet-0')));
      await t.pumpAndSettle();
      final modalRect =
          t.getRect(find.byKey(const ValueKey('right-raw-modal-sheet')));
      expect(modalRect.left, greaterThanOrEqualTo(secondaryRect.left - 0.5));
      expect(modalRect.right, lessThanOrEqualTo(secondaryRect.right + 0.5));
      expect(modalRect.top, greaterThanOrEqualTo(secondaryRect.top - 0.5));
      expect(modalRect.bottom, lessThanOrEqualTo(secondaryRect.bottom + 0.5));
      expect(modalRect.overlaps(primaryRect), isFalse);
      expect(t.takeException(), isNull);
    });
  });

  group('BeeApp center tab long-press QuickAddFan & didChangeMetrics resilience',
      () {
    late BeeDatabase db;
    late LocalRepository repo;
    late ProviderContainer container;
    late Duration oldVisibilityInterval;
    const quickActionsChannel =
        MethodChannel('plugins.flutter.io/quick_actions');

    setUp(() async {
      SharedPreferences.setMockInitialValues({'auto_sync': false});
      oldVisibilityInterval = VisibilityDetectorController.instance.updateInterval;
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(quickActionsChannel, (_) async => null);
      db = BeeDatabase.forTesting(NativeDatabase.memory());
      repo = LocalRepository(db);
      await db.customStatement(
          "INSERT INTO ledgers(id,name,currency) VALUES(1,'QA QuickAdd','CNY')");
      container = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        currentLedgerIdProvider.overrideWith((ref) => 1),
        selectedMonthProvider.overrideWith((ref) => DateTime(2026, 12)),
        syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
        beecountCloudProviderInstance.overrideWith((ref) async => null),
        headerSkinsEnabledProvider.overrideWith((_) => false),
        skinAnimationEnabledProvider.overrideWith((_) => false),
        avatarPathProvider.overrideWith((_) async => null),
      ]);
    });

    tearDown(() async {
      VisibilityDetectorController.instance.updateInterval =
          oldVisibilityInterval;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(quickActionsChannel, null);
      container.dispose();
      await db.close();
    });

    Future<void> pumpBeeApp(WidgetTester t) async {
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: beeTheme(),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const BeeApp(),
          ),
        ),
      );
      for (var i = 0; i < 15; i++) {
        await t.pump(const Duration(milliseconds: 20));
      }
    }

    Future<void> disposeBeeApp(WidgetTester t) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 3));
    }

    for (final parallel in [false, true]) {
      testWidgets('记账入口先校验账本，失效时保留当前页签（${parallel ? '双栏' : '手机'}）',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize =
            parallel ? const Size(1210, 834) : const Size(390, 844);
        addTearDown(t.view.reset);
        container.read(bottomTabIndexProvider.notifier).state = 1;
        container.read(currentLedgerIdProvider.notifier).state = 99;
        await pumpBeeApp(t);
        try {
          final record = find.descendant(
              of: find.byType(LedgerTabBar), matching: find.text('记账'));
          await t.tap(record);
          await t.pump();
          await t.pump(const Duration(milliseconds: 350));
          expect(find.text('请先选择账本'), findsOneWidget);
          expect(container.read(bottomTabIndexProvider), 1);
          expect(find.byType(TransactionEditorPage), findsNothing);

          container.read(currentLedgerIdProvider.notifier).state = 1;
          await t.pump();
          await t.tap(record);
          await t.pump();
          await t.pump(const Duration(milliseconds: 350));
          final editor = t.widget<TransactionEditorPage>(
              find.byType(TransactionEditorPage));
          expect(editor.embeddedInParallelPane, parallel);
          expect(container.read(bottomTabIndexProvider), parallel ? 0 : 1);
          expect(t.takeException(), isNull);
        } finally {
          await disposeBeeApp(t);
        }
      });

      testWidgets('小组件记账保留预填分类和目标导航栈（${parallel ? '双栏' : '手机'}）',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize =
            parallel ? const Size(1210, 834) : const Size(390, 844);
        addTearDown(t.view.reset);
        final id = await repo.createCategory(
            name: '工资', kind: 'income', icon: 'payments');
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        container.read(appInitStateProvider.notifier).state = AppInitState.ready;
        await pumpBeeApp(t);
        try {
          container.read(pendingNewTransactionTypeProvider.notifier).state =
              'income';
          container.read(pendingNewTransactionCategoryIdProvider.notifier).state =
              id;
          container.read(pendingAppLinkActionProvider.notifier).state =
              AppLinkAction.newTransaction;
          await t.pump();
          await t.pump(const Duration(milliseconds: 750));
          await t.pump(const Duration(milliseconds: 400));
          final finder = find.byType(TransactionEditorPage);
          final editor = t.widget<TransactionEditorPage>(finder);
          expect(editor.initialKind, 'income');
          expect(editor.initialCategoryId, id);
          expect(ParallelWorkspaceScope.isSecondaryPaneOf(t.element(finder)),
              parallel);
          expect(t.takeException(), isNull);
        } finally {
          await disposeBeeApp(t);
        }
      });
    }

    testWidgets(
        'keeps QuickAddFan open inside Left pane across spurious no-op didChangeMetrics (iOS overlay regression)',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await pumpBeeApp(t);
      try {
        final primaryRect =
            t.getRect(find.byKey(const ValueKey('parallel-primary-pane')));
        final secondaryRect =
            t.getRect(find.byKey(const ValueKey('parallel-secondary-pane')));
        final recordTab = find.descendant(
          of: find.byType(LedgerTabBar),
          matching: find.text('记账'),
        );
        expect(recordTab, findsOneWidget);

        final gesture = await t.startGesture(t.getCenter(recordTab));
        await t.pump(kLongPressTimeout + const Duration(milliseconds: 100));
        // Simulate iOS/iPadOS firing updateViewportMetrics with identical
        // geometry right after OverlayEntry/ModalBarrier insertion.
        WidgetsBinding.instance.handleMetricsChanged();
        await t.pump(const Duration(milliseconds: 250));

        final fanFinder = find.byType(BeeQuickAddFan);
        expect(fanFinder, findsOneWidget);
        final fan = t.widget<BeeQuickAddFan>(fanFinder);
        expect(fan.progress, greaterThan(0.9));

        // Fan stays strictly confined inside the Left 50% pane.
        final fanRect = t.getRect(fanFinder);
        expect(fanRect.left, greaterThanOrEqualTo(primaryRect.left - 0.5));
        expect(fanRect.right, lessThanOrEqualTo(primaryRect.right + 0.5));
        expect(fanRect.overlaps(secondaryRect), isFalse);

        // Sliding upward onto the middle action (相册) highlights index 1.
        final galleryCenter = t.getCenter(find.byKey(const ValueKey('quick-fan-1')));
        await gesture.moveTo(galleryCenter);
        await t.pump(const Duration(milliseconds: 50));
        expect(t.widget<BeeQuickAddFan>(fanFinder).hoveredIndex, 1);

        // Move back to neutral center and release -> dismisses cleanly.
        await gesture.moveTo(t.getCenter(recordTab));
        await t.pump(const Duration(milliseconds: 50));
        await gesture.up();
        await t.pump(const Duration(milliseconds: 250));
        expect(find.byType(BeeQuickAddFan), findsNothing);
        expect(t.takeException(), isNull);
      } finally {
        await disposeBeeApp(t);
      }
    });

    testWidgets(
        'keeps QuickAddFan open in single-pane phone mode across spurious no-op didChangeMetrics',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await pumpBeeApp(t);
      try {
        expect(find.byType(ParallelWorkspace), findsNothing);
        final recordTab = find.descendant(
          of: find.byType(LedgerTabBar),
          matching: find.text('记账'),
        );
        expect(recordTab, findsOneWidget);

        final gesture = await t.startGesture(t.getCenter(recordTab));
        await t.pump(kLongPressTimeout + const Duration(milliseconds: 100));
        WidgetsBinding.instance.handleMetricsChanged();
        await t.pump(const Duration(milliseconds: 250));

        expect(find.byType(BeeQuickAddFan), findsOneWidget);
        expect(
          t.widget<BeeQuickAddFan>(find.byType(BeeQuickAddFan)).progress,
          greaterThan(0.9),
        );

        await gesture.up();
        await t.pump(const Duration(milliseconds: 250));
        expect(find.byType(BeeQuickAddFan), findsNothing);
        expect(t.takeException(), isNull);
      } finally {
        await disposeBeeApp(t);
      }
    });

    testWidgets(
        'dismisses QuickAddFan when real window geometry changes mid-long-press',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1210, 834);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await pumpBeeApp(t);
      try {
        final recordTab = find.descendant(
          of: find.byType(LedgerTabBar),
          matching: find.text('记账'),
        );
        final gesture = await t.startGesture(t.getCenter(recordTab));
        await t.pump(kLongPressTimeout + const Duration(milliseconds: 250));
        expect(find.byType(BeeQuickAddFan), findsOneWidget);

        // Real fold/resize from 1210x834 -> 390x844 must dismiss the fan.
        t.view.physicalSize = const Size(390, 844);
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byType(BeeQuickAddFan), findsNothing);

        await gesture.up();
        await t.pump(const Duration(milliseconds: 250));
        expect(find.byType(BeeQuickAddFan), findsNothing);
        expect(t.takeException(), isNull);
      } finally {
        await disposeBeeApp(t);
      }
    });
  });
}
