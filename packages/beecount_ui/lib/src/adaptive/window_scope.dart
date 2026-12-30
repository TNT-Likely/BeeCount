import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'window_layout.dart';

/// Content width & partition policy for [V4PageScaffold] and adaptive pages.
enum BeePageWidthPolicy {
  /// Avoids separating hinges when not already in a pane and centers content
  /// within a comfortable reading width (default 720dp) on wide screens.
  comfortable,

  /// Leaves partition/width control to the page (used by dual-pane tabs).
  fullWidth,

  /// Avoids separating hinges when partitioned without capping continuous width.
  unbounded,
}

/// Feature allowlist for progressive rollout and instant compile-time rollback
/// (`--dart-define=BEECOUNT_DUAL_PANES=...` and
/// `--dart-define=BEECOUNT_TABLETOP_VIEWER=true|false`).
@immutable
class BeeAdaptiveConfig {
  const BeeAdaptiveConfig({
    this.homeDualPane = true,
    this.insightsDualPane = true,
    this.assetsDualPane = true,
    this.tabletopViewer = true,
  });

  const BeeAdaptiveConfig.p1Only()
      : homeDualPane = false,
        insightsDualPane = false,
        assetsDualPane = false,
        tabletopViewer = false;

  const BeeAdaptiveConfig.all()
      : homeDualPane = true,
        insightsDualPane = true,
        assetsDualPane = true,
        tabletopViewer = true;

  factory BeeAdaptiveConfig.fromEnvironment() {
    const raw = String.fromEnvironment(
      'BEECOUNT_DUAL_PANES',
      defaultValue: 'home,insights,assets',
    );
    const tabletop = bool.fromEnvironment(
      'BEECOUNT_TABLETOP_VIEWER',
      defaultValue: true,
    );
    return BeeAdaptiveConfig.parse(raw, tabletopViewer: tabletop);
  }

  factory BeeAdaptiveConfig.parse(
    String raw, {
    bool tabletopViewer = true,
  }) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty || trimmed == 'none' || trimmed == 'off') {
      return BeeAdaptiveConfig(
        homeDualPane: false,
        insightsDualPane: false,
        assetsDualPane: false,
        tabletopViewer: tabletopViewer,
      );
    }
    if (trimmed == 'all' || trimmed == '*') {
      return BeeAdaptiveConfig(
        homeDualPane: true,
        insightsDualPane: true,
        assetsDualPane: true,
        tabletopViewer: tabletopViewer,
      );
    }
    final tokens = trimmed
        .split(',')
        .map((token) => token.trim())
        .where((token) => token.isNotEmpty)
        .toSet();
    return BeeAdaptiveConfig(
      homeDualPane: tokens.contains('home'),
      insightsDualPane: tokens.contains('insights'),
      assetsDualPane: tokens.contains('assets'),
      tabletopViewer: tabletopViewer,
    );
  }

  final bool homeDualPane;
  final bool insightsDualPane;
  final bool assetsDualPane;
  final bool tabletopViewer;

  /// True when the top-level Parallel Pages workspace is allowed.
  /// Passing `--dart-define=BEECOUNT_DUAL_PANES=none` disables it cleanly.
  bool get parallelWorkspace =>
      homeDualPane || insightsDualPane || assetsDualPane;

  @override
  bool operator ==(Object other) =>
      other is BeeAdaptiveConfig &&
      homeDualPane == other.homeDualPane &&
      insightsDualPane == other.insightsDualPane &&
      assetsDualPane == other.assetsDualPane &&
      tabletopViewer == other.tabletopViewer;

  @override
  int get hashCode => Object.hash(
        homeDualPane,
        insightsDualPane,
        assetsDualPane,
        tabletopViewer,
      );
}

/// Inherited window geometry, active pane and adaptive policy.
class BeeWindowScope extends InheritedWidget {
  const BeeWindowScope({
    super.key,
    required this.layout,
    required this.config,
    this.lastPointerPosition,
    this.insidePane = false,
    required super.child,
  });

  final BeeWindowLayout layout;
  final BeeAdaptiveConfig config;
  final Offset? lastPointerPosition;

  /// True when descendants are already constrained inside one physical or
  /// logical pane so inner scaffolds do not partition a second time.
  final bool insidePane;

  static BeeWindowScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BeeWindowScope>();

  static BeeWindowScope? readOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BeeWindowScope>();

  static BeeWindowLayout layoutOf(BuildContext context) {
    final scope = maybeOf(context);
    if (scope != null) return scope.layout;
    final media = MediaQuery.maybeOf(context);
    if (media == null) {
      return BeeWindowLayout.resolve(windowSize: Size.zero);
    }
    return BeeWindowLayout.resolve(
      windowSize: media.size,
      displayFeatures: media.displayFeatures,
      viewPadding: media.viewPadding,
      viewInsets: media.viewInsets,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
  }

  static BeeAdaptiveConfig configOf(BuildContext context) =>
      maybeOf(context)?.config ?? BeeAdaptiveConfig.fromEnvironment();

  /// Resolves an anchor point in root-overlay logical coordinates for popups,
  /// sheets and dialogs:
  /// 1. Explicit [explicit] anchor
  /// 2. Triggering widget's [RenderBox] center (if smaller than the full window)
  /// 3. Last observed pointer position from [BeeWindowHost]
  /// 4. Current active pane center
  static Offset? resolveAnchorPoint(
    BuildContext context, {
    Offset? explicit,
  }) {
    final media = MediaQuery.maybeOf(context);
    final windowSize = media?.size;
    final windowRect =
        windowSize != null && windowSize.isFinite && !windowSize.isEmpty
            ? (Offset.zero & windowSize)
            : null;
    bool valid(Offset? p) =>
        p != null && p.isFinite && (windowRect == null || windowRect.contains(p));

    if (valid(explicit)) return explicit;

    final ro = context.findRenderObject();
    if (ro is RenderBox && ro.hasSize && !ro.size.isEmpty) {
      final isSubWindow = windowSize == null ||
          ro.size.width < windowSize.width * 0.9 ||
          ro.size.height < windowSize.height * 0.9;
      if (isSubWindow) {
        final center = ro.localToGlobal(ro.size.center(Offset.zero));
        if (valid(center)) return center;
      }
    }

    final scope = readOf(context);
    if (valid(scope?.lastPointerPosition)) return scope!.lastPointerPosition;

    final layout = scope?.layout ?? layoutOf(context);
    final paneCenter = layout.activePane?.bounds.center;
    if (valid(paneCenter)) return paneCenter;
    return null;
  }

  /// Active (or anchor-matched) pane safe height, keyboard-independent.
  static double availableHeightOf(
    BuildContext context, {
    Offset? anchorPoint,
  }) {
    final scope = maybeOf(context);
    if (scope?.insidePane ?? false) {
      final media = MediaQuery.maybeOf(context);
      if (media != null && !media.size.isEmpty) {
        return (media.size.height - media.viewPadding.vertical)
            .clamp(0.0, media.size.height);
      }
    }
    final layout = scope?.layout ?? layoutOf(context);
    final pane = layout.paneForAnchor(anchorPoint);
    if (pane != null && !pane.safeBounds.isEmpty) {
      return pane.safeBounds.height;
    }
    return MediaQuery.maybeSizeOf(context)?.height ?? 0;
  }

  /// Active (or anchor-matched) pane safe width.
  static double availableWidthOf(
    BuildContext context, {
    Offset? anchorPoint,
  }) {
    final scope = maybeOf(context);
    if (scope?.insidePane ?? false) {
      final media = MediaQuery.maybeOf(context);
      if (media != null && !media.size.isEmpty) {
        return (media.size.width - media.viewPadding.horizontal)
            .clamp(0.0, media.size.width);
      }
    }
    final layout = scope?.layout ?? layoutOf(context);
    final pane = layout.paneForAnchor(anchorPoint);
    if (pane != null && !pane.safeBounds.isEmpty) {
      return pane.safeBounds.width;
    }
    return MediaQuery.maybeSizeOf(context)?.width ?? 0;
  }

  @override
  bool updateShouldNotify(BeeWindowScope oldWidget) =>
      layout != oldWidget.layout ||
      config != oldWidget.config ||
      insidePane != oldWidget.insidePane;
}

/// Top-level window geometry host mounted in `MaterialApp.builder`.
///
/// Tracks the user's last interaction position so popups, sheets and active
/// panes follow the side of a foldable hinge the user tapped, without writing
/// preferences or recreating the Navigator.
class BeeWindowHost extends StatefulWidget {
  const BeeWindowHost({
    super.key,
    required this.child,
    this.config,
  });

  final Widget child;
  final BeeAdaptiveConfig? config;

  @override
  State<BeeWindowHost> createState() => _BeeWindowHostState();
}

class _BeeWindowHostState extends State<BeeWindowHost> {
  Offset? _lastPointer;
  Rect? _lastActivePaneBounds;
  BeeWindowLayout? _lastLayout;

  void _handlePointerDown(PointerDownEvent event) {
    final pos = event.position;
    if (!pos.isFinite) return;
    _lastPointer = pos;
    final layout = _lastLayout;
    if (layout != null && layout.isPartitioned) {
      final hitPane = layout.paneForAnchor(pos);
      if (hitPane != null && hitPane.bounds != _lastActivePaneBounds) {
        setState(() {
          _lastActivePaneBounds = hitPane.bounds;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final layout = BeeWindowLayout.resolve(
      windowSize: media.size,
      displayFeatures: media.displayFeatures,
      viewPadding: media.viewPadding,
      viewInsets: media.viewInsets,
      textDirection: direction,
      anchor: layoutNeedsAnchor(media) ? _lastPointer : null,
      previousPane: _lastActivePaneBounds,
    );
    _lastLayout = layout;
    if (layout.activePane != null) {
      _lastActivePaneBounds = layout.activePane!.bounds;
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      child: BeeWindowScope(
        layout: layout,
        config: widget.config ?? BeeAdaptiveConfig.fromEnvironment(),
        lastPointerPosition: _lastPointer,
        child: widget.child,
      ),
    );
  }

  bool layoutNeedsAnchor(MediaQueryData media) =>
      media.displayFeatures.isNotEmpty;
}

/// Keeps content inside the active physical pane on hinged/folded windows and
/// optionally caps content width on wide continuous screens (iPad / unfolded
/// foldables / tablets).
///
/// On compact continuous phones (`width <= maxWidth` and no active hinge),
/// this widget returns [child] untouched with zero layout delta.
class BeeActivePane extends StatelessWidget {
  const BeeActivePane({
    super.key,
    required this.child,
    this.maxWidth,
    this.alignment = Alignment.topCenter,
    this.hingeMargin = 8,
    this.avoidPartition = true,
    this.backdropColor,
  });

  final Widget child;
  final double? maxWidth;
  final AlignmentGeometry alignment;
  final double hingeMargin;
  final bool avoidPartition;
  final Color? backdropColor;

  @override
  Widget build(BuildContext context) {
    final scope = BeeWindowScope.maybeOf(context);
    final alreadyInPane = scope?.insidePane ?? false;
    final layout = scope?.layout ?? BeeWindowScope.layoutOf(context);

    Widget applyMaxWidth(Widget inner) {
      final cap = maxWidth;
      if (cap == null || !cap.isFinite) return inner;
      return LayoutBuilder(
        builder: (context, constraints) {
          if (!constraints.hasBoundedWidth || constraints.maxWidth <= cap) {
            return inner;
          }
          return Align(
            alignment: alignment,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: cap),
              child: inner,
            ),
          );
        },
      );
    }

    if (avoidPartition &&
        !alreadyInPane &&
        layout.isPartitioned &&
        layout.activePane != null) {
      final paneRect =
          layout.hingeClearedBounds(layout.activePane!, hingeMargin: hingeMargin);
      final media = MediaQuery.of(context);
      final paneMedia = media.removeDisplayFeatures(paneRect);
      return Stack(
        fit: StackFit.expand,
        children: [
          if (backdropColor != null)
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: ColoredBox(color: backdropColor!),
                ),
              ),
            ),
          Positioned.fromRect(
            rect: paneRect,
            child: MediaQuery(
              data: paneMedia,
              child: BeeWindowScope(
                layout: layout,
                config: scope?.config ?? BeeAdaptiveConfig.fromEnvironment(),
                lastPointerPosition: scope?.lastPointerPosition,
                insidePane: true,
                child: applyMaxWidth(child),
              ),
            ),
          ),
        ],
      );
    }

    return applyMaxWidth(child);
  }
}

/// Renders a two-pane master/detail or summary/list composition on both
/// vertically hinged foldables (avoiding the physical hinge) and wide
/// continuous screens (iPad / unfolded foldables).
class BeeTwoPane extends StatelessWidget {
  const BeeTwoPane({
    super.key,
    required this.metrics,
    required this.primary,
    required this.secondary,
    this.primaryFlex = 1,
    this.secondaryFlex = 1,
    this.primaryWidth,
    this.divider,
    this.horizontalPadding = EdgeInsets.zero,
  });

  final BeeDualPaneMetrics metrics;
  final Widget primary;
  final Widget secondary;
  final int primaryFlex;
  final int secondaryFlex;
  final double? primaryWidth;
  final Widget? divider;
  final EdgeInsetsGeometry horizontalPadding;

  @override
  Widget build(BuildContext context) {
    if (!metrics.isDualPane) return primary;
    final scope = BeeWindowScope.maybeOf(context);
    final layout = scope?.layout ?? BeeWindowScope.layoutOf(context);
    final config = scope?.config ?? BeeAdaptiveConfig.fromEnvironment();
    final media = MediaQuery.of(context);
    final isRtl =
        (Directionality.maybeOf(context) ?? TextDirection.ltr) ==
            TextDirection.rtl;

    Widget wrapPane(
      Widget paneChild, {
      required bool isPrimary,
      Rect? subScreen,
    }) {
      Widget wrapped = BeeWindowScope(
        layout: layout,
        config: config,
        lastPointerPosition: scope?.lastPointerPosition,
        insidePane: true,
        child: paneChild,
      );
      final baseMedia =
          subScreen != null ? media.removeDisplayFeatures(subScreen) : media;
      final paneMedia = baseMedia.removePadding(
        removeLeft: isPrimary ? isRtl : !isRtl,
        removeRight: isPrimary ? !isRtl : isRtl,
      );
      return MediaQuery(
        data: paneMedia,
        child: wrapped,
      );
    }

    if (metrics.physicalSplit &&
        metrics.primaryBounds != null &&
        metrics.secondaryBounds != null) {
      final pRect = metrics.primaryBounds!;
      final sRect = metrics.secondaryBounds!;
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fromRect(
            rect: pRect,
            child: wrapPane(primary, isPrimary: true, subScreen: pRect),
          ),
          Positioned.fromRect(
            rect: sRect,
            child: wrapPane(secondary, isPrimary: false, subScreen: sRect),
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.hasBoundedWidth
            ? math.min(constraints.maxWidth, metrics.maxTotalWidth)
            : metrics.maxTotalWidth;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: Padding(
              padding: horizontalPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (primaryWidth != null)
                    SizedBox(
                      width: primaryWidth,
                      child: wrapPane(primary, isPrimary: true),
                    )
                  else
                    Expanded(
                      flex: primaryFlex,
                      child: wrapPane(primary, isPrimary: true),
                    ),
                  divider ?? SizedBox(width: metrics.gap),
                  Expanded(
                    flex: secondaryFlex,
                    child: wrapPane(secondary, isPrimary: false),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
