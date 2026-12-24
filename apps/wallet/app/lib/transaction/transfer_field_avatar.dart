import 'package:material_ui/material_ui.dart';

class TransferFieldAvatar extends StatelessWidget {
  const TransferFieldAvatar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox.square(
          dimension: 24,
          child: FittedBox(child: child),
        ),
      ),
    );
  }
}
