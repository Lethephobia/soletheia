import 'package:flutter/widgets.dart';

/// The available width of the detail pane in a two-pane layout.
class DetailPane extends InheritedWidget {
  const DetailPane._({required this.width, required super.child});

  static const _maxContentWidth = 720.0;

  final double width;

  static Widget measure({required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return DetailPane._(width: constraints.maxWidth, child: child);
      },
    );
  }

  /// Adds any surplus width to the trailing inset inside a full-width scroll view.
  static EdgeInsetsGeometry contentPaddingOf(
    BuildContext context,
    EdgeInsetsGeometry padding,
  ) {
    final pane = context.dependOnInheritedWidgetOfExactType<DetailPane>();
    if (pane == null) return padding;
    final extra = pane.width - padding.horizontal - _maxContentWidth;
    if (extra <= 0) return padding;
    return padding.add(EdgeInsetsDirectional.only(end: extra));
  }

  @override
  bool updateShouldNotify(DetailPane oldWidget) => width != oldWidget.width;
}
