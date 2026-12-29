import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beecount_ui.dart';

/// A modal sheet owned by its host widget, with no route left behind on disposal.
/// Mount inside a Stack and exclude the underlying content's semantics while open.
///
/// The dimmed backdrop covers the entire host (protecting both panes on
/// foldables), while the sheet body stays strictly within the active/anchored
/// pane so it never straddles a physical hinge or fold.
class BeeLocalSheet extends StatelessWidget {
  const BeeLocalSheet({
    super.key,
    required this.title,
    required this.child,
    required this.onClose,
    this.anchorPoint,
  });

  final String title;
  final Widget child;
  final VoidCallback onClose;
  final Offset? anchorPoint;

  @override
  Widget build(BuildContext context) {
    final layout = BeeWindowScope.layoutOf(context);
    final media = MediaQuery.of(context);
    final targetPane = layout.isPartitioned
        ? layout.paneForAnchor(
            anchorPoint ?? BeeWindowScope.readOf(context)?.lastPointerPosition,
          )
        : null;

    Widget buildSheetBody(BuildContext bodyContext, BoxConstraints constraints) {
      final availHeight = constraints.hasBoundedHeight
          ? constraints.maxHeight
          : MediaQuery.sizeOf(bodyContext).height;
      final availWidth = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : MediaQuery.sizeOf(bodyContext).width;
      return Align(
        alignment: Alignment.bottomCenter,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: title,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.min(600.0, availWidth),
              maxHeight: (availHeight * .76).clamp(120.0, availHeight),
            ),
            child: Material(
              color: BeeCardTheme.of(bodyContext).overlay,
              clipBehavior: Clip.antiAlias,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(25)),
              child: BeeSheet(
                title: title,
                onClose: onClose,
                child: child,
              ),
            ),
          ),
        ),
      );
    }

    final Widget positionedSheet;
    if (targetPane != null) {
      final paneRect = layout.hingeClearedBounds(targetPane);
      positionedSheet = Positioned.fromRect(
        rect: paneRect,
        child: MediaQuery(
          data: media.removeDisplayFeatures(paneRect),
          child: LayoutBuilder(builder: buildSheetBody),
        ),
      );
    } else {
      positionedSheet = Positioned.fill(
        child: LayoutBuilder(builder: buildSheetBody),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose();
      },
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        },
        child: Actions(
          actions: {
            DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) {
              onClose();
              return null;
            }),
          },
          child: FocusScope(
            autofocus: true,
            child: Stack(
              children: [
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                    child: ModalBarrier(
                      color: Colors.black.withValues(alpha: .26),
                      dismissible: true,
                      onDismiss: onClose,
                      semanticsLabel: MaterialLocalizations.of(context)
                          .modalBarrierDismissLabel,
                    ),
                  ),
                ),
                positionedSheet,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
