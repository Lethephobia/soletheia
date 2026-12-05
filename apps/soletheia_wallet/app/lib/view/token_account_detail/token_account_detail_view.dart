import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'token_account_detail.dart';

class TokenAccountDetailView extends StatelessWidget {
  const TokenAccountDetailView({
    super.key,
    required this.account,
    required this.decimals,
    required this.symbol,
    this.leading,
  });

  final TokenAccount account;
  final TokenDecimals? decimals;
  final TokenSymbol? symbol;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return TokenDetailScaffold(
      address: account.address.value.toBase58(),
      leading: leading,
      title: AppLocalizations.of(context).tokenAccountDetailTitle,
      body: TokenAccountDetail(
        account: account,
        decimals: decimals,
        symbol: symbol,
      ),
    );
  }
}
