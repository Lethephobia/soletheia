import 'package:material_ui/material_ui.dart';

class TransactionIndexLabel extends StatelessWidget {
  const TransactionIndexLabel(this.index, {super.key});

  final String index;

  @override
  Widget build(BuildContext context) => Text('#$index');
}
