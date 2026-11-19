import 'package:flutter/widgets.dart';

class ReceiveContent extends StatelessWidget {
  const ReceiveContent({super.key, required this.child});

  static const _maxWidth = 480.0;
  static const _padding = EdgeInsets.fromLTRB(16, 16, 16, 88);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Padding(padding: _padding, child: child),
        ),
      ),
    );
  }
}
