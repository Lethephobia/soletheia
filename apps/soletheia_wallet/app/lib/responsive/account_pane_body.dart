import 'package:flutter/widgets.dart';

import 'bp.dart';

class AccountPaneBody extends StatelessWidget {
  const AccountPaneBody({super.key, required this.child});

  static const _maxWidth = 560.0;
  static const _compactMargin = EdgeInsets.symmetric(horizontal: 16);
  static const _mediumMargin = EdgeInsets.symmetric(horizontal: 24);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final margin = switch (Bp.of(context)) {
      Bp.compact => _compactMargin,
      Bp.medium => _mediumMargin,
      _ => EdgeInsets.zero, // The two-pane shell supplies the outer margins.
    };
    return Padding(
      padding: margin,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: child,
        ),
      ),
    );
  }
}
