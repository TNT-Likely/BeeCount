import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/shared/branding/bee_artwork.dart';
import 'package:beecount/pages/shared/navigation/ledger_navigation_rail.dart';
import 'package:beecount/pages/shared/navigation/parallel_workspace.dart';
import 'package:beecount/providers/avatar_providers.dart';
import 'package:beecount/providers/theme_providers.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _verticalHinge = DisplayFeature(
  bounds: Rect.fromLTRB(410, 0, 430, 760),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.unknown,
);

List<Override> _railOverrides() => [
      headerSkinsEnabledProvider.overrideWith((_) => false),
      headerSkinProvider.overrideWith((_) => 'none'),
      skinAnimationEnabledProvider.overrideWith((_) => false),
      avatarPathProvider.overrideWith((_) async => null),
    ];

Widget _wrapApp(
  Widget home, {
  Locale locale = const Locale('zh'),
  Brightness brightness = Brightness.light,
  List<DisplayFeature> displayFeatures = const [],
  BeeAdaptiveConfig config = const BeeAdaptiveConfig.all(),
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
    overrides: _railOverrides(),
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
          child: BeeWindowHost(
            config: config,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: home,
    ),
  );
}

class _TestWorkspaceHarness extends StatefulWidget {
  const _TestWorkspaceHarness({
    required this.controller,
    required this.primaryPages,
    required this.secondaryRoots,
  });

  final ParallelWorkspaceController controller;
  final List<Widget> primaryPages;
  final List<Widget> secondaryRoots;

  @override
  State<_TestWorkspaceHarness> createState() => _TestWorkspaceHarnessState();
}

class _TestWorkspaceHarnessState extends State<_TestWorkspaceHarness> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final layout = BeeWindowScope.layoutOf(context).resolveParallelLayout();
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: ParallelWorkspace(
        layout: layout,
        currentIndex: _currentIndex,
        controller: widget.controller,
        rail: LedgerNavigationRail(
          currentIndex: _currentIndex,
          primaryColor: const Color(0xfff8cc15),
          isDark: isDark,
          l10n: l10n,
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
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
    );
  }
}

Widget _detailPage(String label, {String? nestedLabel}) {
  return Builder(
    builder: (context) {
      final hideBack = ParallelWorkspaceScope.shouldHideBackButton(context);
      return Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ParallelWorkspace layout & geometry', () {
    testWidgets(
        'keeps rail, primary pane, and secondary pane simultaneously reachable in semantics tree',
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
            Scaffold(body: Center(child: Text('Left Home Content'))),
            SizedBox.shrink(),
            SizedBox.shrink(),
            SizedBox.shrink(),
          ],
          secondaryRoots: const [
            Scaffold(body: Center(child: Text('Right Record Content'))),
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

    testWidgets(
        'renders rail, primary, and secondary panes on continuous wide window (1210x834)',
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

      await t.pumpWidget(_wrapApp(
        _TestWorkspaceHarness(
          controller: controller,
          primaryPages: List.generate(
            4,
            (i) => i == 0
                ? Builder(builder: (ctx) {
                    primaryMediaSize = MediaQuery.sizeOf(ctx);
                    primaryMediaPadding = MediaQuery.paddingOf(ctx);
                    return const Scaffold(body: Center(child: Text('primary-0')));
                  })
                : Scaffold(body: Center(child: Text('primary-$i'))),
          ),
          secondaryRoots: List.generate(
            4,
            (i) => i == 0
                ? Builder(builder: (ctx) {
                    secondaryMediaSize = MediaQuery.sizeOf(ctx);
                    return const Scaffold(body: Center(child: Text('secondary-0')));
                  })
                : Scaffold(body: Center(child: Text('secondary-$i'))),
          ),
        ),
      ));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('parallel-workspace-continuous')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('ledger-navigation-rail')),
          findsOneWidget);
      expect(
          find.byKey(const ValueKey('parallel-primary-pane')), findsOneWidget);
      expect(find.byKey(const ValueKey('parallel-secondary-pane')),
          findsOneWidget);

      final railRect = t.getRect(find.byKey(const ValueKey('ledger-navigation-rail')));
      final primaryRect = t.getRect(find.byKey(const ValueKey('parallel-primary-pane')));
      final secondaryRect = t.getRect(find.byKey(const ValueKey('parallel-secondary-pane')));

      expect(railRect.width, 64);
      expect(railRect.right, lessThan(primaryRect.left));
      expect(primaryRect.right, lessThan(secondaryRect.left));
      expect(primaryRect.width, inInclusiveRange(340, 420));
      expect(secondaryRect.width, greaterThanOrEqualTo(500));
      expect(secondaryRect.right, lessThanOrEqualTo(1210));
      expect(primaryMediaSize.width, closeTo(primaryRect.width, 0.5));
      expect(secondaryMediaSize.width, closeTo(secondaryRect.width, 0.5));
      expect(primaryMediaPadding, EdgeInsets.zero);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'respects right safe area (44dp) on unfolded iPhone Duo (951x669)',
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
          primaryPages: List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('parallel-workspace-continuous')),
          findsOneWidget);
      final railRect =
          t.getRect(find.byKey(const ValueKey('ledger-navigation-rail')));
      final primaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-primary-pane')));
      final secondaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-secondary-pane')));

      expect(railRect.right, lessThan(primaryRect.left));
      expect(primaryRect.right, lessThan(secondaryRect.left));
      expect(primaryRect.width, greaterThanOrEqualTo(320));
      expect(secondaryRect.width, greaterThanOrEqualTo(320));
      expect(
        secondaryRect.right,
        lessThanOrEqualTo(951 - 44),
        reason: 'Right pane must not extend into right safe area',
      );
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'renders parallel-workspace-physical on vertical-hinge foldable without overlapping hinge',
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
          primaryPages: List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
        displayFeatures: const [_verticalHinge],
      ));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('parallel-workspace-physical')),
          findsOneWidget);
      final railRect =
          t.getRect(find.byKey(const ValueKey('ledger-navigation-rail')));
      final primaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-primary-pane')));
      final secondaryRect =
          t.getRect(find.byKey(const ValueKey('parallel-secondary-pane')));

      expect(railRect.overlaps(_verticalHinge.bounds), isFalse);
      expect(primaryRect.overlaps(_verticalHinge.bounds), isFalse);
      expect(secondaryRect.overlaps(_verticalHinge.bounds), isFalse);
      expect(railRect.right, lessThan(primaryRect.left));
      expect(primaryRect.right, lessThanOrEqualTo(410 - 8));
      expect(secondaryRect.left, greaterThanOrEqualTo(430 + 8));
      expect(t.takeException(), isNull);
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
          secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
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

      // Open Nested 3 from INSIDE Right pane -> pushes deeper onto Right Navigator!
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

      // Second pop returns directly from Detail 2 -> Right root (Detail 1 was replaced, not stacked!).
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
          secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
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
        'switching tabs preserves each tab Right Navigator stack independently',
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
          secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
        ),
      ));
      await t.pumpAndSettle();

      // Tab 0: increment Left counter and open Tab 0 detail on Right.
      await t.tap(find.byKey(const ValueKey('left-inc-0')));
      await t.tap(find.byKey(const ValueKey('left-open-1-0')));
      await t.pumpAndSettle();
      expect(find.text('detail-for-tab-0'), findsOneWidget);
      expect(find.text('left-counter-0:1'), findsOneWidget);

      // Switch to Tab 1 via rail -> Tab 1 shows its own Left & Right root.
      await t.tap(find.byKey(const ValueKey('rail-tab-1')));
      await t.pumpAndSettle();
      expect(find.text('left-tab-1'), findsOneWidget);
      expect(find.text('right-root-1'), findsOneWidget);

      // Open Tab 1 detail on Right.
      await t.tap(find.byKey(const ValueKey('left-open-1-1')));
      await t.pumpAndSettle();
      expect(find.text('detail-for-tab-1'), findsOneWidget);

      // Switch back to Tab 0 -> Tab 0 still displays its Right detail & Left counter!
      await t.tap(find.byKey(const ValueKey('rail-tab-0')));
      await t.pumpAndSettle();
      expect(find.text('left-counter-0:1'), findsOneWidget);
      expect(find.text('detail-for-tab-0'), findsOneWidget);

      // Reset Tab 0 back to root and verify Tab 1's Right stack is untouched.
      controller.resetDetailToRoot(0);
      await t.pumpAndSettle();
      expect(find.text('right-root-0'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('rail-tab-1')));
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
          primaryPages: List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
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
          primaryPages: List.generate(4, (i) => _StatefulPrimaryTab(tabIndex: i)),
          secondaryRoots: List.generate(4, (i) => _SecondaryRootTab(tabIndex: i)),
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
      expect(beeSheetRect.bottom, lessThanOrEqualTo(secondaryRect.bottom + 0.5));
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

  group('LedgerNavigationRail', () {
    testWidgets(
        'renders Bee logo, quick-add button, 4 tabs, theme toggle and dispatches callbacks',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(800, 720);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final quickAddKey = GlobalKey();
      final tappedTabs = <int>[];
      var quickAddCount = 0;
      var themeToggleCount = 0;

      await t.pumpWidget(_wrapApp(
        Builder(
          builder: (ctx) => Scaffold(
            body: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 64,
                height: 680,
                child: LedgerNavigationRail(
                  currentIndex: 0,
                  primaryColor: const Color(0xfff8cc15),
                  isDark: false,
                  l10n: AppLocalizations.of(ctx),
                  quickAddButtonKey: quickAddKey,
                  onTabTap: tappedTabs.add,
                  onQuickAddTap: () => quickAddCount++,
                  onToggleTheme: () => themeToggleCount++,
                ),
              ),
            ),
          ),
        ),
      ));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('ledger-navigation-rail')),
          findsOneWidget);
      expect(find.byType(BeeIcon), findsOneWidget);
      expect(find.byKey(quickAddKey), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        expect(find.byKey(ValueKey('rail-tab-$i')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('rail-theme-toggle')), findsOneWidget);

      await t.tap(find.byKey(quickAddKey));
      await t.tap(find.byKey(const ValueKey('rail-tab-0')));
      await t.tap(find.byKey(const ValueKey('rail-tab-1')));
      await t.tap(find.byKey(const ValueKey('rail-tab-2')));
      await t.tap(find.byKey(const ValueKey('rail-tab-3')));
      await t.tap(find.byKey(const ValueKey('rail-theme-toggle')));
      await t.pumpAndSettle();

      expect(quickAddCount, 1);
      expect(tappedTabs, [0, 1, 2, 3]);
      expect(themeToggleCount, 1);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'renders cleanly across zh, zh_TW, and en locales in light/dark modes with zero overflow',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(680, 600);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      for (final (locale, brightness, railWidth) in const [
        (Locale('zh'), Brightness.light, 56.0),
        (Locale('zh', 'TW'), Brightness.dark, 56.0),
        (Locale('en'), Brightness.light, 56.0),
        (Locale('en'), Brightness.dark, 64.0),
      ]) {
        late AppLocalizations l10n;
        await t.pumpWidget(_wrapApp(
          Builder(
            builder: (ctx) {
              l10n = AppLocalizations.of(ctx);
              return Scaffold(
                body: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: railWidth,
                    height: 520,
                    child: LedgerNavigationRail(
                      currentIndex: 2,
                      primaryColor: const Color(0xfff8cc15),
                      isDark: brightness == Brightness.dark,
                      l10n: l10n,
                      onTabTap: (_) {},
                      onQuickAddTap: () {},
                      onToggleTheme: () {},
                    ),
                  ),
                ),
              );
            },
          ),
          locale: locale,
          brightness: brightness,
        ));
        await t.pumpAndSettle();

        expect(find.text(l10n.tabHome), findsOneWidget);
        expect(find.text(l10n.tabInsights), findsOneWidget);
        expect(find.text(l10n.tabAssets), findsOneWidget);
        expect(find.text(l10n.tabMine), findsOneWidget);
        expect(
          t.takeException(),
          isNull,
          reason:
              'LedgerNavigationRail overflow/error at locale=$locale brightness=$brightness width=$railWidth',
        );
      }
    });
  });
}
