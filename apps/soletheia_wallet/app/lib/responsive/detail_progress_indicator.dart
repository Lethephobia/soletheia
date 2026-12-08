import 'package:material_ui/material_ui.dart';

/// Shows progress for one independently loading part of a detail view.
class DetailProgressIndicator extends StatelessWidget {
  const DetailProgressIndicator({super.key, required this.semanticsLabel});

  static const _size = 24.0;

  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: SizedBox.square(
        dimension: _size,
        child: CircularProgressIndicator(semanticsLabel: semanticsLabel),
      ),
    );
  }
}
