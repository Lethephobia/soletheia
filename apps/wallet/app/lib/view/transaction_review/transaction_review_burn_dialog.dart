import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/mint_display_info_view_model.dart';
import '../../token/token_amount_label.dart';
import '../../token/token_avatar.dart';

class TransactionReviewBurnDialog extends ConsumerWidget {
  const TransactionReviewBurnDialog({super.key, required this.burns});

  final List<BurnCheckedInstructionDraft> burns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supporting = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final entries = [
      for (final burn in burns)
        (burn, ref.watch(mintDisplayInfoViewModelProvider(burn.mint))),
    ];
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.transactionReviewBurnTitle),
      content: SizedBox(
        width: DialogTheme.of(context).constraints?.maxWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(l10n.transactionReviewBurnMessage),
            for (final (burn, info) in entries)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  TokenAvatar(info),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        DefaultTextStyle.merge(
                          style: theme.textTheme.bodyLarge,
                          child: TokenAmountLabel(
                            amount: burn.amount.toDecimalString(burn.decimals),
                            symbol: info.symbol,
                            symbolStyle: supporting,
                          ),
                        ),
                        Text(burn.mint.value.toBase58(), style: supporting),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.transactionReviewBurnAndSend),
        ),
      ],
    );
  }
}
