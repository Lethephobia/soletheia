import 'package:material_ui/material_ui.dart';

/// Aligns both labels on their text baseline when they fit on one line.
class WrappingTitle extends StatelessWidget {
  const WrappingTitle({
    super.key,
    required this.title,
    required this.suffix,
  });

  final Widget title;
  final Widget suffix;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: title,
            ),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: suffix,
          ),
        ],
      ),
    );
  }
}
