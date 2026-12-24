import 'package:material_ui/material_ui.dart';

class ChipBorder extends RoundedRectangleBorder {
  const ChipBorder({
    super.side,
    super.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  // Ink adds the border dimensions to RawChip's built-in 32dp minimum.
  // Paint the outline inside that height without shrinking the tap target.
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ChipBorder copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) {
    return ChipBorder(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }
}
