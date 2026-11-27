import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'token_account_detail.dart';

class TokenAccountDetailView extends StatelessWidget {
  const TokenAccountDetailView({
    super.key,
    required this.mint,
    required this.tokenAccountAddress,
  });

  final String mint;
  final String tokenAccountAddress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailScaffold(
      mint: mint,
      title: l10n.tokenAccountDetailTitle,
      sliverBuilder: (holding, info) {
        for (final account in holding.accounts) {
          if (base58.encode(account.address.value.bytes) ==
              tokenAccountAddress) {
            return TokenAccountDetail(
              account: account,
              decimals: holding.mintAccount.decimals,
              symbol: info.symbol,
            );
          }
        }
        return SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text(l10n.tokenAccountDetailUnavailable)),
        );
      },
    );
  }
}
