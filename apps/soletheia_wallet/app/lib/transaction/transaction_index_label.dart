import 'package:material_ui/material_ui.dart';

class TransactionIndexLabel extends StatelessWidget {
  const TransactionIndexLabel(this.index, {super.key, this.roles});

  final String index;
  final String? roles;

  @override
  Widget build(BuildContext context) {
    return Text(roles == null ? '#$index' : '#$index · $roles');
  }
}
