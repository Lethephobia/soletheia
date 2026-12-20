import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/token_detail_tile.dart';
import 'transaction_review_logs_dialog.dart';

class TransactionReviewLogsTile extends StatelessWidget {
  const TransactionReviewLogsTile({
    super.key,
    required this.logs,
  });

  final List<String> logs;

  @override
  Widget build(BuildContext context) {
    return TokenDetailTile(
      leading: const Icon(Icons.terminal),
      title: Text(AppLocalizations.of(context).transactionReviewLogsTile),
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (context) => TransactionReviewLogsDialog(logs: logs),
        );
      },
    );
  }
}
