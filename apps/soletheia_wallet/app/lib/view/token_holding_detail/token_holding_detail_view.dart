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
    return TokenDetailScaffold(
      mint: mint,
      fallbackTitle: l10n.tokenHoldingDetailTitle,
      titleBuilder: (token, info) {
        return TokenAmountLabel(
          token: token,
          info: info,
          symbolStyle: Theme.of(context).textTheme.bodyMedium,
        );
      },
      sliverBuilder: (token, info) => TokenHoldingDetail(token, info: info),
    );
  }
}
