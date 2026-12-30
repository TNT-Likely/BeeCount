import 'package:beecount_business_ui/annual_report.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'annual/widgets/annual_report_sections.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/category_rollup.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../utils/month_range.dart';
import '../../utils/share_origin.dart';
import 'annual/annual_story_page.dart';
import 'annual/annual_reminder.dart';
import 'annual/bindings/annual_poster_projection.dart';
import '../../data/db.dart';
import '../../services/export/share_poster_types.dart';
import '../../services/export/share_poster_service.dart';
import '../shared/widgets/community_honor_widgets.dart';

/// 年度账单数据
class AnnualReportData {
  final int year;
  final int? ledgerId;
  final String currencyCode;
  final int totalDays;
  final int totalRecords;
  final double totalIncome;
  final double totalExpense;
  final double netSavings;
  final List<CategoryTotal> topExpenseCategories;
  final List<({int month, double income, double expense})> monthlyData;
  final Transaction? largestExpense;
  final Transaction? largestIncome;
  final Transaction? firstRecord;
  final Category? largestExpenseCategory;
  final Category? largestIncomeCategory;
  final Category? firstRecordCategory;
  final int maxConsecutiveDays;

  const AnnualReportData({
    required this.year,
    this.ledgerId,
    this.currencyCode = 'CNY',
    required this.totalDays,
    required this.totalRecords,
    required this.totalIncome,
    required this.totalExpense,
    required this.netSavings,
    required this.topExpenseCategories,
    required this.monthlyData,
    this.largestExpense,
    this.largestIncome,
    this.firstRecord,
    this.largestExpenseCategory,
    this.largestIncomeCategory,
    this.firstRecordCategory,
    this.maxConsecutiveDays = 0,
  });
}

/// 年度账单数据 Provider
final annualReportDataProvider = FutureProvider.autoDispose
    .family<AnnualReportData?, int>((ref, year) async {
  final ledgerId = ref.watch(currentLedgerIdProvider);
  final repo = ref.watch(repositoryProvider);
  ref.watch(statsRefreshProvider);
  ref.watch(currentMonthStartDayProvider);

  // 获取年度收支总额
  final (income, expense) =
      await repo.yearlyTotals(ledgerId: ledgerId, year: year);

  if (income == 0 && expense == 0) {
    return null; // 无数据
  }

  // 获取年度交易记录(年 = 12 个自定义周期,design D4;[start, end) 半开)
  final ledger = await repo.getLedgerById(ledgerId);
  final sd = (ledger?.monthStartDay ?? 1).clamp(1, 28);
  final yr = yearRangeFor(year, sd);
  final startDate = yr.start;
  final endDate = yr.end;
  final transactions = await repo.getTransactionsByLedgerInRange(
    ledgerId: ledgerId,
    start: startDate,
    end: endDate,
  );

  // 计算记账天数
  final uniqueDays = <String>{};
  for (final tx in transactions) {
    uniqueDays.add(DateFormat('yyyy-MM-dd').format(tx.happenedAt));
  }
  final totalDays = uniqueDays.length;

  // 获取分类统计
  final categoryTotals = await repo.totalsByTopCategory(
    ledgerId: ledgerId,
    type: 'expense',
    start: startDate,
    end: endDate,
  );

  // 计算总支出用于百分比
  final totalExpenseForPercent =
      categoryTotals.fold<double>(0, (sum, c) => sum + c.total);

  // 转换为 CategoryTotal 列表
  final topCategories = categoryTotals.take(5).map((c) {
    return CategoryTotal(
      id: c.id,
      name: c.name,
      icon: c.icon,
      total: c.total,
      percentage:
          totalExpenseForPercent > 0 ? c.total / totalExpenseForPercent : 0,
    );
  }).toList();

  // 获取月度数据
  final monthlyData = <({int month, double income, double expense})>[];
  for (int m = 1; m <= 12; m++) {
    final (monthIncome, monthExpense) = await repo.monthlyTotals(
      ledgerId: ledgerId,
      month: DateTime(year, m),
    );
    monthlyData.add((month: m, income: monthIncome, expense: monthExpense));
  }

  // 找出最大支出、最大收入、首笔记录
  Transaction? largestExpense;
  Transaction? largestIncome;
  Transaction? firstRecord;

  // 「最大单笔」按折算值(nativeAmount)比较,否则多币种下 5000 JPY(≈250 CNY)
  // 会因原币数字大被误判为比 300 CNY 更大的支出。展示仍是各笔原币金额。
  double conv(Transaction t) => t.nativeAmount ?? t.amount;
  for (final tx in transactions) {
    if (tx.type == 'expense') {
      if (largestExpense == null || conv(tx) > conv(largestExpense)) {
        largestExpense = tx;
      }
    } else if (tx.type == 'income') {
      if (largestIncome == null || conv(tx) > conv(largestIncome)) {
        largestIncome = tx;
      }
    }
    if (firstRecord == null || tx.happenedAt.isBefore(firstRecord.happenedAt)) {
      firstRecord = tx;
    }
  }

  // 获取分类信息
  Category? largestExpenseCategory;
  Category? largestIncomeCategory;
  Category? firstRecordCategory;

  if (largestExpense?.categoryId != null) {
    largestExpenseCategory =
        await repo.getCategoryById(largestExpense!.categoryId!);
  }
  if (largestIncome?.categoryId != null) {
    largestIncomeCategory =
        await repo.getCategoryById(largestIncome!.categoryId!);
  }
  if (firstRecord?.categoryId != null) {
    firstRecordCategory = await repo.getCategoryById(firstRecord!.categoryId!);
  }

  // 计算最长连续记账天数
  final sortedDays = uniqueDays.toList()..sort();
  int maxConsecutive = 0;
  int currentConsecutive = 1;

  for (int i = 1; i < sortedDays.length; i++) {
    final prev = DateTime.parse(sortedDays[i - 1]);
    final curr = DateTime.parse(sortedDays[i]);
    if (curr.difference(prev).inDays == 1) {
      currentConsecutive++;
      if (currentConsecutive > maxConsecutive) {
        maxConsecutive = currentConsecutive;
      }
    } else {
      currentConsecutive = 1;
    }
  }
  if (sortedDays.length == 1) maxConsecutive = 1;

  return AnnualReportData(
    year: year,
    ledgerId: ledgerId,
    currencyCode: ledger?.currency.toUpperCase() ?? 'CNY',
    totalDays: totalDays,
    totalRecords: transactions.length,
    totalIncome: income,
    totalExpense: expense,
    netSavings: income - expense,
    topExpenseCategories: topCategories,
    monthlyData: monthlyData,
    largestExpense: largestExpense,
    largestIncome: largestIncome,
    firstRecord: firstRecord,
    largestExpenseCategory: largestExpenseCategory,
    largestIncomeCategory: largestIncomeCategory,
    firstRecordCategory: firstRecordCategory,
    maxConsecutiveDays: maxConsecutive,
  );
});

/// 年度账单页面。数据与原生导出保留 App 绑定。
class AnnualReportPage extends ConsumerStatefulWidget {
  final int? initialYear;
  const AnnualReportPage({super.key, this.initialYear});
  @override
  ConsumerState<AnnualReportPage> createState() => _AnnualReportPageState();
}

class _AnnualReportPageState extends ConsumerState<AnnualReportPage> {
  final _pageController = PageController();
  int _currentPage = 0;
  late int _selectedYear;
  bool _generatingPoster = false;
  AnnualReminder? _settings;
  int? _viewed;
  @override
  void initState() {
    super.initState();
    final now = ref.read(annualClockProvider)();
    _selectedYear = widget.initialYear ??
        invitationYear(now, ref.read(currentMonthStartDayProvider)) ??
        now.year;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openAnnualStory() {
    if (!AnnualStoryPage.supported) return;
    final ledgerId = ref.read(currentLedgerIdProvider);
    final year = _selectedYear;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AnnualStoryPage(year: year, ledgerId: ledgerId),
      ),
    );
  }

  void _openPreferencesSheet(AnnualReminder? store, int currentYear) {
    final l = AppLocalizations.of(context);
    final cards = BeeCardTheme.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cards.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(sheetContext).hintColor.withValues(alpha: .28),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l.annualReportPreferences,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (store != null)
                ValueListenableBuilder<AnnualState>(
                  valueListenable: store,
                  builder: (context, state, _) => SwitchListTile.adaptive(
                    key: const ValueKey('annual-reminder-switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l.annualInviteSetting,
                      style: const TextStyle(fontSize: 14),
                    ),
                    value: !state.muted,
                    onChanged: (enabled) => store.change(
                      enabled ? 'enable' : 'mute',
                      currentYear - 1,
                    ),
                  ),
                ),
              if (AnnualStoryPage.supported)
                ListTile(
                  key: const ValueKey('annual-more-story'),
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xff10182b),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: const BeeLineIcon(
                      'Sparkles',
                      size: 18,
                      color: Color(0xffffd999),
                    ),
                  ),
                  title: Text(
                    l.annualStoryTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    l.annualSpecialSubtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(sheetContext).hintColor,
                    ),
                  ),
                  trailing: const BeeLineIcon('ChevronRight', size: 18),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openAnnualStory();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cards = BeeCardTheme.of(context);
    final dataAsync = ref.watch(annualReportDataProvider(_selectedYear));
    final now = ref.read(annualClockProvider)();
    final currentYear = now.year;
    final store = ref.watch(annualReminderProvider).valueOrNull;
    if (store != _settings) {
      _settings = store;
      _viewed = null;
      if (store != null) unawaited(store.refresh(currentYear - 1));
    }
    if (store != null &&
        _viewed != _selectedYear &&
        dataAsync.valueOrNull != null &&
        !now.isBefore(
            yearRangeFor(_selectedYear, ref.read(currentMonthStartDayProvider))
                .end)) {
      final year = _selectedYear;
      _viewed = year;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _settings == store &&
            _selectedYear == year &&
            ModalRoute.of(context)?.isCurrent == true) {
          unawaited(store.change('view', year));
        }
      });
    }
    final years = {...List.generate(5, (i) => currentYear - i), _selectedYear}
        .toList()
      ..sort((a, b) => b.compareTo(a));
    final showMoreMenu = store != null || AnnualStoryPage.supported;
    Widget? buildSpecialCard({required bool festive}) =>
        AnnualStoryPage.supported
            ? _AnnualSpecialEventCard(
                key: const ValueKey('annual-story'),
                year: _selectedYear,
                festive: festive,
                onTap: _openAnnualStory,
              )
            : null;
    return Scaffold(
        backgroundColor: cards.canvas,
        body: SafeArea(
            child: Column(children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
              child: Row(children: [
                BeeIconButton(
                    key: const ValueKey('annual-close'),
                    label: l.commonClose,
                    onPressed: () => Navigator.maybePop(context),
                    icon: const BeeLineIcon('X', size: 22)),
                const SizedBox(width: 4),
                Expanded(
                    child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(l.annualReportTitle,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600)))),
                const SizedBox(width: 8),
                Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                        color: cards.surface,
                        borderRadius: BorderRadius.circular(13)),
                    child: DropdownButton<int>(
                        key: const ValueKey('annual-year'),
                        value: _selectedYear,
                        underline: const SizedBox.shrink(),
                        dropdownColor: cards.surface,
                        borderRadius: BorderRadius.circular(16),
                        items: [
                          for (final year in years)
                            DropdownMenuItem(
                                value: year,
                                child: Text('$year',
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)))
                        ],
                        onChanged: (year) {
                          if (year != null) {
                            setState(() => _selectedYear = year);
                          }
                        })),
                if (showMoreMenu) ...[
                  const SizedBox(width: 4),
                  BeeIconButton(
                      key: const ValueKey('annual-more'),
                      label: l.annualReportPreferences,
                      onPressed: () =>
                          _openPreferencesSheet(store, currentYear),
                      icon: const BeeLineIcon('Ellipsis', size: 20)),
                ],
              ])),
          Expanded(
              child: dataAsync.when(
                  skipLoadingOnReload: true,
                  loading: () => Center(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(l.annualReportGenerating)
                      ])),
                  error: (e, _) => Center(
                      child: Padding(
                          padding: const EdgeInsets.all(24),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            const BeeLineIcon('CircleAlert', size: 40),
                            const SizedBox(height: 16),
                            Text('${l.commonError}: $e',
                                textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            TextButton(
                                onPressed: () => ref.invalidate(
                                    annualReportDataProvider(_selectedYear)),
                                child: Text(l.helpCenterRetry))
                          ]))),
                  data: (data) {
                    // 仅在同一账本内复用刷新前的快照。
                    if (dataAsync.isLoading &&
                        data?.ledgerId != ref.watch(currentLedgerIdProvider)) {
                      return Center(child: Text(l.annualReportGenerating));
                    }
                    if (data == null) {
                      final emptySpecial = buildSpecialCard(
                        festive: isAnnualSpecialSeason(now, 1),
                      );
                      return Center(
                          child: SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const BeeLineIcon('Inbox', size: 48),
                                    const SizedBox(height: 16),
                                    Text(l.annualReportNoData(_selectedYear),
                                        textAlign: TextAlign.center),
                                    if (emptySpecial != null) ...[
                                      const SizedBox(height: 20),
                                      emptySpecial,
                                    ],
                                  ])));
                    }
                    final monthStartDay =
                        ref.watch(currentMonthStartDayProvider);
                    final isSpecialSeason =
                        isAnnualSpecialSeason(now, monthStartDay);
                    final specialCard =
                        buildSpecialCard(festive: isSpecialSeason);
                    return Column(children: [
                      Expanded(
                          child: PageView(
                              controller: _pageController,
                              onPageChanged: (page) =>
                                  setState(() => _currentPage = page),
                              children: annualReportSections(
                                context,
                                data,
                                monthStartDay: monthStartDay,
                                firstPageFooter:
                                    isSpecialSeason ? specialCard : null,
                                lastPageFooter:
                                    isSpecialSeason ? null : specialCard,
                              ))),
                      Padding(
                          padding: const EdgeInsets.fromLTRB(17, 10, 17, 5),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < 7; i++)
                                  Semantics(
                                      label: '${i + 1} / 7',
                                      selected: i == _currentPage,
                                      child: GestureDetector(
                                          onTap: () => _pageController.animateToPage(i,
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              curve: Curves.easeOut),
                                          child: Padding(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 4, vertical: 9),
                                              child: AnimatedContainer(
                                                  duration: const Duration(
                                                      milliseconds: 200),
                                                  width: i == _currentPage
                                                      ? 24
                                                      : 7,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                      color: i == _currentPage
                                                          ? Theme.of(context)
                                                              .colorScheme
                                                              .primary
                                                          : Theme.of(context).hintColor.withValues(alpha: .2),
                                                      borderRadius: BorderRadius.circular(4))))))
                              ])),
                      Padding(
                          padding: const EdgeInsets.fromLTRB(17, 0, 17, 14),
                          child: SizedBox(
                              width: double.infinity,
                              child: BeeButton(
                                  key: const ValueKey('annual-generate-poster'),
                                  label: l.annualReportShareButton,
                                  onPressed:
                                      _generatingPoster || dataAsync.isLoading
                                          ? null
                                          : _generatePoster,
                                  icon: const BeeLineIcon('Share', size: 18))))
                    ]);
                  })),
        ])));
  }

  Future<void> _generatePoster() async {
    if (_generatingPoster) return;
    final dataAsync = ref.read(annualReportDataProvider(_selectedYear));
    if (dataAsync.isLoading) return;
    final data = dataAsync.asData?.value;
    if (data == null) return;

    final l10n = AppLocalizations.of(context);
    final primaryColor = ref.read(primaryColorProvider);
    final monthStartDay = ref.read(currentMonthStartDayProvider);

    setState(() => _generatingPoster = true);

    // Track cancellation so a late render never pops the underlying page.
    bool loadingShown = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation(primaryColor),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.annualReportGenerating,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() => loadingShown = false);

    try {
      // Precache logo image
      await precacheImage(const AssetImage('assets/logo2.png'), context);

      // Create poster widget
      final community = ref.read(githubCommunityProvider);
      final Widget? communityMark = (community.isBound &&
              community.prefs.showPosterStamp &&
              community.profile!.hasPosterChopHonor)
          ? CommunityPosterChop(profile: community.profile!)
          : null;
      final posterKey = GlobalKey();
      final poster = RepaintBoundary(
        key: posterKey,
        child: AnnualReportPoster(
          data: data,
          primaryColor: primaryColor,
          monthStartDay: monthStartDay,
          communityMark: communityMark,
        ),
      );

      // Render to image using offscreen rendering
      final pngBytes = await _renderPosterToImage(poster, posterKey);

      if (!mounted || !loadingShown) return;
      loadingShown = false;
      Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog

      // Show preview dialog
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (dialogContext) => _AnnualReportPosterPreview(
          initialImageBytes: pngBytes,
          data: data,
          primaryColor: primaryColor,
          monthStartDay: monthStartDay,
          communityMark: communityMark,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      if (loadingShown) {
        loadingShown = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
      showBeeToast(context, '${l10n.commonError}: $e', tone: BeeTone.error);
    } finally {
      if (mounted) setState(() => _generatingPoster = false);
    }
  }

  Future<Uint8List> _renderPosterToImage(Widget poster, GlobalKey key) async {
    // Use a temporary overlay to render the widget
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: -10000, // Off-screen
        child: Material(
          color: Colors.transparent,
          child: poster,
        ),
      ),
    );

    Overlay.of(context).insert(overlayEntry);

    // Wait for the widget to be laid out and images to load
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Failed to find render boundary');
      }

      final image = await boundary.toImage(pixelRatio: 2.0);
      try {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        return byteData!.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      overlayEntry.remove();
    }
  }
}

/// 年度账单海报预览对话框
class _AnnualReportPosterPreview extends StatefulWidget {
  final Uint8List initialImageBytes;
  final AnnualReportData data;
  final Color primaryColor;
  final int monthStartDay;
  final Widget? communityMark;

  const _AnnualReportPosterPreview({
    required this.initialImageBytes,
    required this.data,
    required this.primaryColor,
    required this.monthStartDay,
    this.communityMark,
  });

  @override
  State<_AnnualReportPosterPreview> createState() =>
      _AnnualReportPosterPreviewState();
}

class _AnnualReportPosterPreviewState
    extends State<_AnnualReportPosterPreview> {
  late Uint8List _imageBytes;
  bool _hideIncome = false;
  bool _isGenerating = false;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _imageBytes = widget.initialImageBytes;
  }

  Future<void> _toggleHideIncome() async {
    if (_isGenerating || _isExporting) return;
    final previousHideIncome = _hideIncome;
    setState(() {
      _hideIncome = !_hideIncome;
      _isGenerating = true;
    });

    try {
      // 重新生成海报
      final posterKey = GlobalKey();
      final poster = RepaintBoundary(
        key: posterKey,
        child: AnnualReportPoster(
          data: widget.data,
          primaryColor: widget.primaryColor,
          hideIncome: _hideIncome,
          monthStartDay: widget.monthStartDay,
          communityMark: widget.communityMark,
        ),
      );

      final pngBytes = await _renderPosterToImage(poster, posterKey);

      if (mounted) {
        setState(() {
          _imageBytes = pngBytes;
          _isGenerating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _hideIncome = previousHideIncome;
        });
        showBeeToast(context, AppLocalizations.of(context).commonError,
            tone: BeeTone.error);
      }
    }
  }

  Future<Uint8List> _renderPosterToImage(Widget poster, GlobalKey key) async {
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: -10000,
        child: Material(
          color: Colors.transparent,
          child: poster,
        ),
      ),
    );

    Overlay.of(context).insert(overlayEntry);

    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Failed to find render boundary');
      }

      final image = await boundary.toImage(pixelRatio: 2.0);
      try {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        return byteData!.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      overlayEntry.remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BeeAnnualPosterPreview(
        title: l.annualReportTitle,
        closeLabel: l.commonClose,
        privacyLabel:
            _hideIncome ? l.sharePosterShowIncome : l.sharePosterHideIncome,
        saveLabel: l.sharePosterSave,
        shareLabel: l.sharePosterShare,
        preview: Image.memory(_imageBytes, fit: BoxFit.contain),
        busy: _isGenerating || _isExporting,
        hideIncome: _hideIncome,
        onPrivacy: _toggleHideIncome,
        onSave: () => _savePoster(context),
        onShare: () => _sharePoster(context),
        onShareAnchored: (anchor) => _sharePoster(context, anchor: anchor),
        onClose: () => Navigator.pop(context));
  }

  Future<void> _savePoster(BuildContext context) async {
    if (_isGenerating || _isExporting) return;
    setState(() => _isExporting = true);
    final l = AppLocalizations.of(context);
    try {
      final result = await SharePosterService.savePosterToGallery(_imageBytes);
      if (!context.mounted) return;
      switch (result) {
        case SavePosterResult.success:
          showBeeToast(context, l.annualReportSaveSuccess,
              tone: BeeTone.success);
          Navigator.pop(context);
          break;
        case SavePosterResult.accessDenied:
          showBeeToast(context, l.sharePosterPermissionDenied,
              tone: BeeTone.warning);
          break;
        case SavePosterResult.failed:
          showBeeToast(context, l.sharePosterSaveFailed, tone: BeeTone.error);
          break;
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _sharePoster(BuildContext context, {Rect? anchor}) async {
    if (_isGenerating || _isExporting) return;
    setState(() => _isExporting = true);
    try {
      await SharePosterService.sharePoster(
        _imageBytes,
        sharePositionOrigin: anchor ?? resolveSharePositionOrigin(context),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }
}

/// Dark-gold seasonal entry card bridging the conventional annual report and
/// the immersive 3D "A Year in Orbit" special experience.
class _AnnualSpecialEventCard extends StatelessWidget {
  const _AnnualSpecialEventCard({
    super.key,
    required this.year,
    required this.festive,
    required this.onTap,
  });
  final int year;
  final bool festive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const gold = Color(0xffffd595);
    const cream = Color(0xfffff7e6);
    const soft = Color(0xffc5cee0);
    return Material(
      color: const Color(0xff080e1d),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: gold.withValues(alpha: .28)),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: .34,
                  child: Image.asset(
                    'assets/year/orbit.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xff050914).withValues(alpha: .92),
                        const Color(0xff050914).withValues(alpha: .62),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const BeeLineIcon(
                                    'Sparkles',
                                    size: 13,
                                    color: gold,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      l.annualInviteName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: gold,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: gold.withValues(alpha: .16),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: gold.withValues(alpha: .36),
                                  ),
                                ),
                                child: Text(
                                  festive
                                      ? l.annualSpecialBadge
                                      : l.annualSpecialReplayBadge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: gold,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            l.annualSpecialHeadline(year),
                            style: const TextStyle(
                              color: cream,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.annualSpecialSubtitle,
                            style: const TextStyle(
                              color: soft,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xffffe6b2), Color(0xffffc169)],
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        child: Text(
                          '${l.annualSpecialAction} →',
                          style: const TextStyle(
                            color: Color(0xff281905),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
