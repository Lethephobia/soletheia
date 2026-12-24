import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/responsive.dart';

/// Read inline selectable values in place of TextSpan's placeholder characters.
Finder findDetailText(String expected) {
  return find.byWidgetPredicate((widget) {
    if (widget is! Text) return false;
    if (widget.data != null) return widget.data == expected;
    final span = widget.textSpan;
    if (span is! TextSpan) return false;
    final text = StringBuffer(span.text ?? '');
    for (final child in span.children ?? const <InlineSpan>[]) {
      if (child case WidgetSpan(
        child: DetailSelectionArea(child: Text(:final data)),
      )) {
        text.write(data);
      } else {
        text.write(child.toPlainText());
      }
    }
    return text.toString() == expected;
  }, description: 'detail text "$expected"');
}
