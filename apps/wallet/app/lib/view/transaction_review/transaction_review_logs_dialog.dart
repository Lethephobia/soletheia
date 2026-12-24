import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'transaction_review_logs.dart';

class TransactionReviewLogsDialog extends StatelessWidget {
  const TransactionReviewLogsDialog({super.key, required this.logs});

  final List<String> logs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ScaffoldMessenger(
      child: Stack(
        children: [
          AlertDialog(
            title: Text(l10n.transactionReviewLogs),
            content: SizedBox(
              width: DialogTheme.of(context).constraints?.maxWidth,
              child: SingleChildScrollView(
                child: TransactionReviewLogs(logs: logs),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.transactionReviewLogsClose),
              ),
            ],
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: Scaffold(backgroundColor: Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }
}
