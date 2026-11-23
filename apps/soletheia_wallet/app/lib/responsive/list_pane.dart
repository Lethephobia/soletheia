import 'package:flutter/widgets.dart';

import 'bp.dart';
import 'pane_breakpoint.dart';

class ListPane extends StatelessWidget {
  const ListPane({super.key, required this.child});

  static const _expandedWidth = 360.0;
  static const _largeWidth = 412.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = PaneBreakpoint.of(context).isAtLeast(Bp.large)
        ? _largeWidth
        : _expandedWidth;
    return SizedBox(width: width, child: child);
  }
}
