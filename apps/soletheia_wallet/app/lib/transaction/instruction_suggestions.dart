import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class InstructionSuggestions extends StatelessWidget {
  const InstructionSuggestions({
    super.key,
    required this.anchor,
    required this.child,
  });

  final Rect anchor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Dialog and SafeArea can consume the keyboard and system insets.
    final media = MediaQueryData.fromView(View.of(context));
    final above = anchor.top - media.viewPadding.top;
    final below =
        media.size.height -
        math.max(media.viewInsets.bottom, media.viewPadding.bottom) -
        anchor.bottom;
    final opensUp = below < 240 && above > below;
    final height = math.min(320.0, (opensUp ? above : below) - 4);
    if (height <= 0) return const SizedBox.shrink();
    return Stack(
      children: [
        Positioned(
          left: anchor.left,
          top: opensUp ? null : anchor.bottom + 4,
          bottom: opensUp ? media.size.height - anchor.top + 4 : null,
          width: anchor.width,
          child: TextFieldTapRegion(
            child: ExcludeFocus(
              child: Material(
                elevation: 3,
                color: theme.colorScheme.surfaceContainerLow,
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: height),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.all(4),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
