import 'package:flutter/widgets.dart';

import 'bp.dart';
import 'pane_breakpoint.dart';

/// Limits the content inside the scrollable, keeping the viewport full width.
class DetailPaneContent extends StatelessWidget {
  const DetailPaneContent({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.child,
  }) : _isSliver = false;

  const DetailPaneContent.sliver({
    super.key,
    required this.padding,
    required Widget sliver,
  }) : child = sliver,
       _isSliver = true;

  static const _maxWidth = 720.0;

  final EdgeInsetsGeometry padding;
  final Widget child;
  final bool _isSliver;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    // The navigator and its route can have different widths during a resize.
    // Let the viewport constrain the content in the same layout pass.
    if (_isSliver) {
      return SliverPadding(
        padding: padding,
        sliver: wide
            ? SliverConstrainedCrossAxis(maxExtent: _maxWidth, sliver: child)
            : child,
      );
    }
    return Padding(
      padding: padding,
      child: wide
          ? Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(width: _maxWidth, child: child),
            )
          : child,
    );
  }
}
