import 'dart:math' as math;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

/// Keeps the journal viewport usable when the header and bottom navigation
/// leave little space. Requires a bounded height. App data and the journal's
/// own list controller stay owned by the caller; this controller only moves the
/// compact page header.
///
/// When [dualPane] is enabled and active (wide continuous iPad/unfolded screen
/// or sufficiently wide vertical physical hinge), places [header] + [reminders]
/// in the primary pane and [journal] in the secondary pane while keeping all
/// caller-owned keys/controllers intact.
class BeeHomeLayout extends StatelessWidget {
  const BeeHomeLayout({
    super.key,
    required this.header,
    required this.reminders,
    required this.journal,
    this.controller,
    this.dualPane,
  });

  final Widget header, reminders, journal;
  final ScrollController? controller;
  final BeeDualPaneMetrics? dualPane;

  @override
  Widget build(BuildContext context) {
    final metrics = dualPane;
    if (metrics != null && metrics.isDualPane) {
      final bottomPad = MediaQuery.paddingOf(context).bottom + 16;
      return BeeTwoPane(
        key: const ValueKey('home-dual-pane'),
        metrics: metrics,
        primaryFlex: 44,
        secondaryFlex: 56,
        primary: SingleChildScrollView(
          controller: controller,
          padding: EdgeInsets.only(bottom: bottomPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, reminders],
          ),
        ),
        secondary: SafeArea(
          bottom: false,
          child: journal,
        ),
      );
    }

    return BeeActivePane(
      maxWidth: 720,
      child: LayoutBuilder(builder: (context, bounds) {
        assert(bounds.hasBoundedHeight);
        if (bounds.maxHeight >= 620) {
          return Column(
              children: [header, reminders, Expanded(child: journal)]);
        }
        return SingleChildScrollView(
            controller: controller,
            child: Column(children: [
              header,
              reminders,
              SizedBox(
                  height: math.max(280, bounds.maxHeight * .7), child: journal),
            ]));
      }),
    );
  }
}
