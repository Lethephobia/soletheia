import 'package:flutter/widgets.dart';

import 'bp.dart';
import 'pane_breakpoint.dart';

class WalletAccountPaneBody extends StatelessWidget {
  const WalletAccountPaneBody({super.key, required this.child});

  static const _compactMargin = EdgeInsets.symmetric(horizontal: 16);
  static const _mediumMargin = EdgeInsets.symmetric(horizontal: 24);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final margin = switch (PaneBreakpoint.of(context)) {
      Bp.compact => _compactMargin,
      Bp.medium => _mediumMargin,
      _ => EdgeInsets.zero, // The two-pane shell supplies the outer margins.
    };
    return Padding(padding: margin, child: child);
  }
}
