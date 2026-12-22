import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'token_account_detail.dart';

class TokenAccountDetailView extends StatelessWidget {
  const TokenAccountDetailView({
    super.key,
    required this.account,
    required this.isOwned,
    required this.decimals,
    required this.symbol,
    this.leading,
    this.progress,
  });

  final TokenAccount account;
  final bool isOwned;
  final TokenDecimals? decimals;
  final TokenSymbol? symbol;
  final Widget? leading;
  final Widget? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailScaffold(
      address: account.address.value.toBase58(),
      leading: leading,
      progress: progress,
      title: account.isAssociated
          ? l10n.tokenAccountDetailAssociatedTitle
          : l10n.tokenAccountDetailTitle,
      body: TokenAccountDetail(
        account: account,
        isOwned: isOwned,
        decimals: decimals,
        symbol: symbol,
      ),
    );
  }
}
