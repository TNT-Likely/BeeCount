import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../../providers/security_providers.dart';
import '../../../report/annual/annual_reminder.dart';
import '../../../report/annual/annual_story_page.dart';

enum AnnualChoice { open, mute }

class AnnualInvitation extends ConsumerStatefulWidget {
  const AnnualInvitation(
      {super.key, required this.blocked, required this.onClassic, this.now});
  final bool blocked;
  final ValueChanged<int> onClassic;
  final DateTime? now;

  @override
  ConsumerState<AnnualInvitation> createState() => _AnnualInvitationState();
}

class _AnnualInvitationState extends ConsumerState<AnnualInvitation>
    with WidgetsBindingObserver {
  DateTime get _now => widget.now ?? ref.read(annualClockProvider)();
  int? get _year =>
      invitationYear(_now, ref.read(currentMonthStartDayProvider));
  Timer? _timer, _expiry, _recheck;
  int _attempt = 0;
  int? _ledger;
  int? _readyYear;
  bool _waiting = false;
  DialogRoute<AnnualChoice>? _dialog;
  AnnualReminder? _session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _begin();
  }

  void _begin() {
    _cancel();
    _ledger = ref.read(currentLedgerIdProvider);
    _readyYear = null;
    _session = null;
    if (_now.month > 2) {
      final reminder = ref.read(annualReminderProvider).valueOrNull;
      if (reminder != null && reminder.hasPending) {
        unawaited(reminder.refresh(_now.year - 1));
      }
      return;
    }
    _waiting = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_interaction);
    _timer = Timer(const Duration(milliseconds: 650), _check);
  }

  void _interaction(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerScrollEvent) _cancel();
  }

  void _cancel() {
    _attempt++;
    _timer?.cancel();
    if (_waiting) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_interaction);
      _waiting = false;
    }
  }

  void _dismiss() {
    _cancel();
    _expiry?.cancel();
    _recheck?.cancel();
    _readyYear = null;
    final route = _dialog;
    _dialog = null;
    if (route != null && route.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dismiss();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(_begin);
    } else {
      _dismiss();
    }
  }

  bool _safe(int attempt, [int? year]) {
    if (!mounted ||
        attempt != _attempt ||
        widget.blocked ||
        (year != null && year != _year) ||
        ref.read(currentLedgerIdProvider) != _ledger ||
        ref.read(bottomTabIndexProvider) != 0 ||
        ref.read(isAppLockedProvider) ||
        ref.read(showPrivacyScreenProvider) ||
        ref.read(pendingAppLinkActionProvider) != null ||
        ref.read(importProgressProvider).running ||
        ref.read(cloudRestoreProgressProvider).running ||
        ModalRoute.of(context)?.isCurrent != true ||
        !TickerMode.of(context) ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return false;
    }
    final focus = FocusManager.instance.primaryFocus?.context;
    return focus?.findAncestorWidgetOfExactType<EditableText>() == null &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
  }

  Future<void> _check() async {
    final attempt = _attempt;
    try {
      if (!_safe(attempt)) return;
      final ledger = await ref
          .read(currentLedgerProvider.future)
          .timeout(const Duration(seconds: 5));
      if (!mounted || ledger == null || ledger.id != _ledger) return;
      final year = invitationYear(_now, ledger.monthStartDay);
      if (year == null || !_safe(attempt, year)) {
        return;
      }
      final store = await ref.read(annualReminderProvider.future);
      if (store == null || !_safe(attempt, year)) {
        return;
      }
      if (store.dismissed(year)) return;
      _session = store;
      bool safe() =>
          _safe(attempt, year) &&
          ref.read(annualReminderProvider).valueOrNull == store &&
          ref.read(currentLedgerProvider).valueOrNull?.id == ledger.id;
      if (!await store.refresh(year) ||
          !safe() ||
          !store.value.available(year)) {
        return;
      }
      if (!store.value.canClaim(year) && !store.value.showBar(year, _now)) {
        return;
      }
      final summary = await annualPreview(
          ref.read(databaseProvider), ledger.id, year, ledger.monthStartDay);
      if (summary.entries == 0 || !safe()) return;
      setState(() => _readyYear = year);
      final granted = await store.claim(year, _now);
      if (!mounted || _session != store || _ledger != ledger.id) return;
      if (attempt == _attempt || _readyYear == year) {
        _scheduleExpiry(store.value, year, ledger.monthStartDay);
      }
      if (!granted || !safe() || !store.value.available(year)) return;
      _cancel();
      final route = _dialog = DialogRoute<AnnualChoice>(
        context: context,
        barrierColor: const Color(0x9900040e),
        builder: (context) => AnnualCover(
            year: year,
            summary: summary,
            private: ledger.isShared || ref.read(hideAmountsProvider)),
      );
      setState(() {});
      final choice =
          await Navigator.of(context, rootNavigator: true).push(route);
      if (!mounted ||
          _dialog != route ||
          ref.read(annualReminderProvider).valueOrNull != store) {
        return;
      }
      _dialog = null;
      if (choice == AnnualChoice.open) _open(year);
      if (choice == AnnualChoice.mute) {
        unawaited(store.change('mute', year));
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l.annualInviteMuted),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
              label: l.annualInviteUndo,
              onPressed: () {
                if (mounted &&
                    ref.read(annualReminderProvider).valueOrNull == store) {
                  unawaited(store.change('undo', year));
                }
              }),
        ));
      }
    } catch (_) {
      // A failed invitation never prevents recording or opening the manual report.
    } finally {
      if (attempt == _attempt) _cancel();
      if (mounted) setState(() {});
    }
  }

  void _scheduleExpiry(AnnualState state, int year, int day) {
    _expiry?.cancel();
    if (!state.showBar(year, _now)) return;
    final end = DateTime(year + 1, 1, day + 31);
    final until = state.barExpiry.isBefore(end) ? state.barExpiry : end;
    _recheck?.cancel();
    final store = _session;
    if (store != null && store.request != null) {
      _recheck = Timer.periodic(const Duration(minutes: 1), (timer) async {
        if (!mounted || store != _session || !store.value.showBar(year, _now)) {
          timer.cancel();
          return;
        }
        if (ref.read(bottomTabIndexProvider) == 0 &&
            !ref.read(isAppLockedProvider)) {
          await store.refresh(year);
          if (mounted && store == _session && !store.value.available(year)) {
            _dismiss();
            setState(() => _readyYear = null);
          }
        }
      });
    }
    _expiry = Timer(until.difference(_now), () {
      if (mounted) setState(() => _readyYear = null);
    });
  }

  void _open(int year) {
    final id = ref.read(currentLedgerIdProvider);
    if (id != _ledger || year != _year) return;
    if (!AnnualStoryPage.supported) {
      widget.onClassic(year);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            AnnualStoryPage(year: year, ledgerId: id, invited: true)));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(isAppLockedProvider, (previous, locked) {
      if (locked) {
        _dismiss();
      } else if (previous == true &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        setState(_begin);
      }
    });
    final store = ref.watch(annualReminderProvider).valueOrNull;
    final id = ref.watch(currentLedgerIdProvider);
    final year = _readyYear;
    final ledger = _session == null ? null : ref.watch(currentLedgerProvider);
    if (widget.blocked && _dialog != null) _dismiss();
    if (id != _ledger ||
        (_session != null && store != _session) ||
        (ledger != null &&
            ledger.hasValue &&
            ledger.valueOrNull?.id != _ledger)) {
      _dismiss();
      _readyYear = null;
      _session = null;
      return const SizedBox.shrink();
    }
    if (year == null ||
        store == null ||
        widget.blocked ||
        _dialog != null ||
        year != _year) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    return ValueListenableBuilder<AnnualState>(
      valueListenable: store,
      builder: (context, state, _) => !state.showBar(year, _now)
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
              child: BeeSurface(
                  padding: const EdgeInsets.only(left: 14),
                  child: Row(children: [
                    const BeeLineIcon('Sparkles', size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text('$year · ${l.annualInviteName}',
                            style: const TextStyle(fontSize: 13))),
                    TextButton(
                        onPressed: () => _open(year),
                        child: Text(l.annualInviteOpen)),
                    IconButton(
                        tooltip: l.annualInviteClose,
                        onPressed: () => store.change('hide', year),
                        icon: const BeeLineIcon('X', size: 16)),
                  ]))),
    );
  }
}

class AnnualCover extends StatelessWidget {
  const AnnualCover(
      {super.key,
      required this.year,
      required this.summary,
      required this.private});
  final int year;
  final AnnualPreview summary;
  final bool private;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final count = NumberFormat.decimalPattern(l.localeName);
    final title = private
        ? l.annualInviteQuiet
        : summary.entries == 1
            ? l.annualInviteOne
            : summary.entries < 30
                ? l.annualInviteShort
                : summary.active == 1
                    ? l.annualInviteDay
                    : l.annualInviteDays(count.format(summary.active));
    const gold = Color(0xffffd595);
    const white = Color(0xfffff9e9);
    const soft = Color(0xffc5cbd9);
    const night = Color(0xff040812);
    return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
        child: Dialog(
            backgroundColor: night,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            clipBehavior: Clip.antiAlias,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 372),
                child: Stack(children: [
                  SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        height: 212,
                        decoration: const BoxDecoration(
                            image: DecorationImage(
                                image: AssetImage('assets/year/orbit.jpg'),
                                fit: BoxFit.cover)),
                        foregroundDecoration: const BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                              Color(0xad000000),
                              Colors.transparent,
                              night
                            ],
                                stops: [
                              0,
                              .47,
                              1
                            ]))),
                    Padding(
                        padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                        child: Column(children: [
                          Text(l.annualInviteYear('$year'),
                              style: const TextStyle(
                                  color: gold,
                                  fontSize: 13,
                                  letterSpacing: 1.5)),
                          const SizedBox(height: 8),
                          Semantics(
                              header: true,
                              child: Text(title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2))),
                          const SizedBox(height: 9),
                          Text(
                              private || summary.entries == 1
                                  ? l.annualInvitePrivacy
                                  : l.annualInviteEntries(
                                      count.format(summary.entries)),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: soft, fontSize: 14, height: 1.5)),
                          const SizedBox(height: 20),
                          DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [
                                    Color(0xffffe6b2),
                                    Color(0xffffc169)
                                  ]),
                                  borderRadius: BorderRadius.circular(16)),
                              child: TextButton(
                                  autofocus: true,
                                  style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xff281905),
                                      minimumSize:
                                          const Size(double.infinity, 50)),
                                  onPressed: () =>
                                      Navigator.pop(context, AnnualChoice.open),
                                  child: Text(
                                      '${l.annualInviteStart('$year')}  →',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600)))),
                          TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, AnnualChoice.mute),
                              style: TextButton.styleFrom(
                                  foregroundColor: soft,
                                  minimumSize: const Size(44, 48)),
                              child: Text(l.annualInviteMute,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 13))),
                        ])),
                  ])),
                  Positioned(
                      top: 8,
                      left: 19,
                      right: 8,
                      child: Row(children: [
                        Expanded(
                            child: Text(l.annualInviteName,
                                style: const TextStyle(
                                    color: gold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1))),
                        IconButton(
                            tooltip: l.commonClose,
                            onPressed: () => Navigator.pop(context),
                            style: IconButton.styleFrom(
                                backgroundColor: Colors.black54),
                            icon:
                                const BeeLineIcon('X', size: 18, color: white)),
                      ])),
                ]))));
  }
}
