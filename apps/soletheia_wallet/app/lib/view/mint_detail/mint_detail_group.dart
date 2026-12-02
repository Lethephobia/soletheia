import 'package:material_ui/material_ui.dart';

import '../../token.dart';

class MintDetailGroup extends StatelessWidget {
  const MintDetailGroup({super.key, required this.heading, this.child});

  final String heading;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: TokenFieldLabel(heading)),
        ?child,
      ],
    );
  }
}
