import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';

class MetadataUriClipper extends CustomClipper<Path> {
  const MetadataUriClipper(this.textKey, this.padding);

  static const _radius = Radius.circular(4);

  final GlobalKey textKey;
  final EdgeInsets padding;

  @override
  Path getClip(Size size) {
    final paragraph = textKey.currentContext?.findRenderObject();
    if (paragraph is! RenderParagraph) {
      return Path()..addRect(Offset.zero & size);
    }

    final boxes = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: paragraph.text.toPlainText().length,
      ),
      boxHeightStyle: BoxHeightStyle.includeLineSpacingMiddle,
    );
    final path = Path();
    for (final box in boxes) {
      final line = Rect.fromLTRB(
        box.left,
        box == boxes.first ? 0 : box.top,
        box.right + padding.horizontal,
        box == boxes.last ? size.height : box.bottom + padding.vertical,
      );
      path.addRRect(RRect.fromRectAndRadius(line, _radius));
    }
    return path;
  }

  @override
  bool shouldReclip(MetadataUriClipper oldClipper) => true;
}
