import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/main/home/widgets/annual_invitation.dart';
import 'package:beecount/pages/report/annual/annual_reminder.dart';
import 'package:beecount/providers.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  final now = DateTime(2027, 1, 1, 10);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('结账后 31 个自然日，兼容自定义起算日与闰年', () {
    expect(invitationYear(DateTime(2026, 12, 31, 23, 59, 59), 1), isNull);
    expect(invitationYear(DateTime(2027), 1), 2026);
    expect(invitationYear(DateTime(2027, 2), 1), isNull);
    expect(invitationYear(DateTime(2025, 1, 9, 23, 59, 59), 10), isNull);
    expect(invitationYear(DateTime(2025, 1, 10), 10), 2024);
    expect(invitationYear(DateTime(2025, 2, 9, 23, 59, 59), 10), 2024);
    expect(invitationYear(DateTime(2025, 2, 10), 10), isNull);
  });

  test('本地在重启后不补弹，提示条到期、撤销、设置重开与不同账号隔离', () async {
    final first = AnnualReminder(prefs, 'local');
    expect(await first.claim(2026, now), isTrue);
    final next = AnnualReminder(prefs, 'local');
    expect(await next.claim(2026, now), isFalse);
    expect(next.value.showBar(2026, DateTime(2027, 1, 8, 9, 59, 59)), isTrue);
    expect(next.value.showBar(2026, DateTime(2027, 1, 8, 10)), isFalse);
    await next.change('mute', 2026);
    expect(AnnualReminder(prefs, 'local').value.canClaim(2027), isFalse);
    expect(AnnualReminder(prefs, 'elsewhere').value.canClaim(2026), isTrue);
    await next.change('undo', 2026);
    expect(next.value.showBar(2026, now), isTrue);
    await next.change('mute', 2026);
    await next.change('enable', 2026);
    expect(next.value.showBar(2026, now), isFalse);
    expect(next.value.canClaim(2027), isTrue);
    await next.change('view', 2027);
    await next.change('view', 2025);
    expect(next.value.viewedYear, 2027);
    expect(next.value.canClaim(2027), isFalse);
  });

  test('离线不抢弹窗，离线关闭和已读落盘，回到同一账号后重试', () async {
    final calls = <String>[];
    final first =
        AnnualReminder(prefs, 'account', request: (action, year) async {
      throw StateError('offline');
    });
    expect(await first.claim(2026, now), isFalse);
    expect(first.hasPending, isFalse);
    await first.change('mute', 2026);
    await first.change('view', 2026);
    first.dispose();
    var server = const AnnualState();
    final second =
        AnnualReminder(prefs, 'account', request: (action, year) async {
      calls.add(action);
      server = server.apply(action, year, now);
      return {...server.toJson(), 'granted': false};
    });
    expect(second.value.muted, isTrue);
    expect(await second.refresh(2026), isTrue);
    expect(calls, ['mute', 'view']);
    expect(second.hasPending, isFalse);
    expect(server.viewedYear, 2026);
    expect(server.muted, isTrue);
  });

  group('真实本地 SQLite 与首页', () {
    late BeeDatabase db;
    late AnnualReminder store;
    late Ledger ledger;
    setUp(() async {
      db = BeeDatabase.forTesting(NativeDatabase.memory());
      final repo = LocalRepository(db);
      final id =
          await repo.createLedger(name: 'PRIVATE_LEDGER', currency: 'CNY');
      ledger = (await repo.getLedgerById(id))!;
      store = AnnualReminder(prefs, 'local');
      for (final (kind, excluded, date) in [
        ('expense', false, DateTime(2026, 1, 5)),
        ('expense', true, DateTime(2026, 1, 7)),
        ('transfer', false, DateTime(2026, 1, 8)),
        ('income', false, DateTime(2027, 1, 1)),
      ]) {
        await db.into(db.transactions).insert(TransactionsCompanion.insert(
            ledgerId: id,
            type: kind,
            amount: 12345.67,
            excludeFromStats: Value(excluded),
            note: const Value('PRIVATE_NOTE'),
            happenedAt: Value(date)));
      }
    });
    tearDown(() async {
      store.dispose();
      await db.close();
    });

    test('只统计本账本实际计入的收支，不读取金额或备注', () async {
      expect(
          await annualPreview(db, ledger.id, 2026, 1), (entries: 1, active: 1));
      expect(await annualPreview(db, ledger.id, 2026, 10),
          (entries: 1, active: 1));
      expect(
          await annualPreview(db, ledger.id, 2025, 1), (entries: 0, active: 0));
    });

    Future<void> present(WidgetTester tester,
        {bool blocked = false, bool hidden = false}) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(ProviderScope(
          overrides: [
            annualReminderProvider.overrideWith((ref) async => store),
            currentLedgerProvider.overrideWith((ref) => Stream.value(ledger)),
            currentLedgerIdProvider.overrideWith((ref) => ledger.id),
            databaseProvider.overrideWithValue(db),
            hideAmountsProvider.overrideWith((ref) => hidden),
          ],
          child: MaterialApp(
            theme: beeTheme(),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
                body: AnnualInvitation(
                    now: now, blocked: blocked, onClassic: (_) {})),
          )));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      await tester.pumpAndSettle();
    }

    testWidgets('只有一笔时的邀请，关闭后保留可关闭提示条', (tester) async {
      await present(tester);
      expect(find.text('这一笔，也值得记住'), findsOneWidget);
      expect(find.textContaining('PRIVATE'), findsNothing);
      expect(find.textContaining('12345'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('2026 · 一笔一光年'), findsOneWidget);
      await tester.tap(find.byTooltip('收起本年度提示条'));
      await tester.pumpAndSettle();
      expect(store.value.hiddenYear, 2026);
      expect(find.text('2026 · 一笔一光年'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('隐私文案，不再提醒可以立即撤销', (tester) async {
      await present(tester, hidden: true);
      expect(find.text('你的年度星图已就绪'), findsOneWidget);
      expect(find.textContaining('一笔，也'), findsNothing);
      await tester.tap(find.text('以后不再提醒我看年报'));
      await tester.pumpAndSettle();
      expect(store.value.muted, isTrue);
      await tester.tap(find.text('撤销'));
      await tester.pumpAndSettle();
      expect(store.value.muted, isFalse);
      expect(find.text('2026 · 一笔一光年'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('高优先级事项不消费展示机会', (tester) async {
      await present(tester, blocked: true);
      expect(find.byType(AnnualCover), findsNothing);
      expect(store.value.canClaim(2026), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
