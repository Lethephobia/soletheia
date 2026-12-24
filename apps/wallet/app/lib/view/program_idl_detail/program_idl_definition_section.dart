import 'package:material_ui/material_ui.dart';

import '../../token.dart';

class ProgramIdlDefinitionSection extends StatelessWidget {
  const ProgramIdlDefinitionSection({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: TokenFieldLabel(title)),
        child,
      ],
    );
  }
}
