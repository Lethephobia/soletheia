import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';

class TransactionCreationFab extends StatelessWidget {
  const TransactionCreationFab({super.key, required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).transactionHistoryCreateLabel;
    void open() {
      const TransactionCreationRoute().push<void>(context);
    }

    const icon = Icon(Icons.add);
    if (extended) {
      return FloatingActionButton.extended(
        heroTag: null,
        onPressed: open,
        icon: icon,
        label: Text(label),
      );
    }
    return FloatingActionButton(
      heroTag: null,
      tooltip: label,
      onPressed: open,
      child: icon,
    );
  }
}
