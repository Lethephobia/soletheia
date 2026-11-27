import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'token_holding_detail.dart';

class TokenHoldingDetailView extends StatelessWidget {
  const TokenHoldingDetailView({super.key, required this.mint});

  final String mint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return TokenDetailScaffold(
      mint: mint,
      title: l10n.tokenHoldingDetailTitle,
      flexibleTitleBuilder: (token, info) {
        return TokenAmountLabel(
          amount: token.totalAmount.toDecimalString(token.mintAccount.decimals),
          symbol: info.symbol,
          maxLines: 1,
          symbolStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
      },
      sliverBuilder: (token, info) => TokenHoldingDetail(token, info: info),
    );
  }
}
