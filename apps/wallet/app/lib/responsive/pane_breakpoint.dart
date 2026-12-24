import 'package:flutter/widgets.dart';

import 'bp.dart';

/// The available width class of the entire list-detail layout, before it splits.
class PaneBreakpoint extends InheritedWidget {
  const PaneBreakpoint._({required this.value, required super.child});

  final Bp value;

  static Widget measure({required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return PaneBreakpoint._(
          value: Bp.fromConstraints(constraints),
          child: child,
        );
      },
    );
  }

  static Bp of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PaneBreakpoint>()!.value;
  }

  @override
  bool updateShouldNotify(PaneBreakpoint oldWidget) => value != oldWidget.value;
}
