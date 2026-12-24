import 'package:material_ui/material_ui.dart';

import 'detail_selection_area.dart';

/// Keeps selection local to a value, even when several share a line.
class DetailValueText extends StatelessWidget {
  const DetailValueText(this.text, {super.key, this.style})
    : _parts = null,
      unitStyle = null,
      maxLines = null;

  /// For localized measurements and counts, never arbitrary user text.
  DetailValueText.numbers(this.text, {super.key, this.style})
    : _parts = _number.allMatches(text),
      unitStyle = null,
      maxLines = null;

  /// Explicit parts keep dates intact and digits in token symbols unselectable.
  DetailValueText.parts(
    this.text, {
    super.key,
    this.style,
    required List<String> values,
    this.unitStyle,
    this.maxLines,
  }) : _parts = _orderedParts(text, values);

  static Iterable<Match> _orderedParts(String text, List<String> values) sync* {
    var offset = 0;
    for (final value in values) {
      final match = value.allMatches(text, offset).firstOrNull;
      if (match == null) continue;
      yield match;
      offset = match.end;
    }
  }

  static final _number = RegExp(
    r'[+-]?\d+(?:[.,\u00a0\u202f]\d+)*(?:[eE][+-]?\d+)?',
  );

  final String text;
  final TextStyle? style;
  final TextStyle? unitStyle;
  final int? maxLines;
  final Iterable<Match>? _parts;

  @override
  Widget build(BuildContext context) {
    final parts = _parts;
    if (parts == null) {
      return DetailSelectionArea(child: Text(text, style: style));
    }

    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    final spans = <InlineSpan>[];
    var offset = 0;
    for (final part in parts) {
      if (offset < part.start) {
        spans.add(
          TextSpan(text: text.substring(offset, part.start), style: unitStyle),
        );
      }
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: DetailSelectionArea(
            child: Text(
              text.substring(part.start, part.end),
              style: style,
              maxLines: maxLines,
              overflow: overflow,
            ),
          ),
        ),
      );
      offset = part.end;
    }
    if (offset < text.length) {
      spans.add(TextSpan(text: text.substring(offset), style: unitStyle));
    }
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
