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
    required this.isCloseAuthority,
    required this.mint,
    required this.symbol,
    this.nftName,
    this.leading,
    this.progress,
  });

  final TokenAccount account;
  final bool isOwned;
  final bool isCloseAuthority;
  final MintAccount? mint;
  final TokenSymbol? symbol;
  final String? nftName;
  final Widget? leading;
  final Widget? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailScaffold(
      address: account.address.value.toBase58(),
      leading: leading,
      progress: progress,
      subtitle: nftName,
      title: account.isAssociated
          ? l10n.tokenAccountDetailAssociatedTitle
          : l10n.tokenAccountDetailTitle,
      body: TokenAccountDetail(
        account: account,
        isOwned: isOwned,
        isCloseAuthority: isCloseAuthority,
        mint: mint,
        symbol: symbol,
      ),
    );
  }
}
