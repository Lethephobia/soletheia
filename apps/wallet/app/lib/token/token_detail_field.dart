import 'package:material_ui/material_ui.dart';

import 'token_field_label.dart';

class TokenDetailField extends StatelessWidget {
  const TokenDetailField({super.key, required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [TokenFieldLabel(label), value],
    );
  }
}
