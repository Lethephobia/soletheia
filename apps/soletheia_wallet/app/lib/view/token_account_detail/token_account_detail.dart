import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';

class TokenAccountDetail extends StatelessWidget {
  const TokenAccountDetail({
    super.key,
    required this.account,
    required this.decimals,
    required this.symbol,
  });

  static const _padding = EdgeInsets.all(16);

  final TokenAccount account;
  final TokenDecimals decimals;
  final TokenSymbol? symbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SliverPadding(
      padding: _padding,
      sliver: SliverToBoxAdapter(
        child: TokenDetailSection(
          children: [
            TokenDetailAddressField(
              label: l10n.tokenAccountDetailAddress,
              address: base58.encode(account.address.value.bytes),
              copyTooltip: l10n.tokenAccountDetailCopyAddress,
              copiedMessage: l10n.tokenAccountDetailAddressCopied,
            ),
            TokenDetailField(
              label: l10n.tokenAccountDetailBalance,
              value: TokenAmountLabel(
                amount: account.amount.toDecimalString(decimals),
                symbol: symbol,
                symbolStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            TokenDetailAddressField(
              label: l10n.tokenAccountDetailOwner,
              address: base58.encode(account.owner.bytes),
              copyTooltip: l10n.tokenAccountDetailCopyOwner,
              copiedMessage: l10n.tokenAccountDetailOwnerCopied,
            ),
            TokenDetailAddressField(
              label: l10n.tokenAccountDetailMint,
              address: base58.encode(account.mint.value.bytes),
              copyTooltip: l10n.mintDetailCopyMintAddress,
              copiedMessage: l10n.mintDetailMintAddressCopied,
            ),
            TokenDetailField(
              label: l10n.tokenAccountDetailAta,
              value: Text(
                account.isAssociated
                    ? l10n.tokenAccountDetailAtaYes
                    : l10n.tokenAccountDetailAtaNo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
