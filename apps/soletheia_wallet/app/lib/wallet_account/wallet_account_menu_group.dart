import 'package:material_ui/material_ui.dart';

class WalletAccountMenuGroup extends StatelessWidget {
  const WalletAccountMenuGroup({
    super.key,
    this.shape = const RoundedRectangleBorder(),
    required this.children,
  });

  final List<Widget> children;
  static const _padding = EdgeInsets.all(4);
  final ShapeBorder shape;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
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
