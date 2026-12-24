import 'package:material_ui/material_ui.dart';

/// Keeps a covered detail page mounted without measuring its offstage text.
class DetailSelectionArea extends StatelessWidget {
  const DetailSelectionArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final active = ModalRoute.isCurrentOf(context) ?? true;
    if (!active) return SelectionContainer.disabled(child: child);
    return SelectionArea(child: child);
  }
}
