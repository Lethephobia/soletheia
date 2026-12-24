import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'transaction_review_logs_dialog.dart';

class TransactionReviewLogsButton extends StatelessWidget {
  const TransactionReviewLogsButton({
    super.key,
    required this.logs,
    required this.enabled,
  });

  final List<String> logs;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.terminal),
      label: Text(AppLocalizations.of(context).transactionReviewLogsButton),
      onPressed: !enabled
          ? null
          : () {
              showDialog<void>(
                context: context,
                builder: (context) => TransactionReviewLogsDialog(logs: logs),
              );
            },
    );
  }
}
