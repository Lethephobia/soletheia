import 'package:material_ui/material_ui.dart';

class WalletAccountMenuGroup extends StatelessWidget {
  const WalletAccountMenuGroup({
    super.key,
    required this.color,
    this.shape = const RoundedRectangleBorder(),
    required this.children,
  });

  static const _padding = EdgeInsets.all(4);
  final Color color;
  final ShapeBorder shape;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: shape,
      child: Padding(
        padding: _padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
