import 'package:material_ui/material_ui.dart';

class TransactionIndexLabel extends StatelessWidget {
  const TransactionIndexLabel(this.index, {super.key, this.suffix});

  final String index;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Text(suffix == null ? '#$index' : '#$index · $suffix');
  }
}
