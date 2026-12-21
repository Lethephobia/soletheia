import 'package:material_ui/material_ui.dart';

class TransferFieldProgressIndicator extends StatelessWidget {
  const TransferFieldProgressIndicator({
    super.key,
    required this.semanticsLabel,
  });

  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          semanticsLabel: semanticsLabel,
        ),
      ),
    );
  }
}
