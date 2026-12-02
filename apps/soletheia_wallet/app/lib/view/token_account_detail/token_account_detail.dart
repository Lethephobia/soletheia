import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class TokenAccountDetail extends StatelessWidget {
  const TokenAccountDetail({
    super.key,
    required this.account,
    required this.decimals,
    required this.symbol,
  });

  static const _groupSpacing = 16.0;

  final TokenAccount account;
  final TokenDecimals decimals;
  final TokenSymbol? symbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SliverPadding(
      padding: DetailPane.contentPaddingOf(
        context,
        const EdgeInsets.all(_groupSpacing),
      ),
      sliver: SliverList.list(
        children: [
          TokenDetailSection(
            children: [
              TokenDetailAddressField(
                label: l10n.tokenAccountDetailAddress,
                address: account.address.value,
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
                address: account.owner,
                copyTooltip: l10n.tokenAccountDetailCopyOwner,
                copiedMessage: l10n.tokenAccountDetailOwnerCopied,
              ),
              TokenDetailAddressField(
                label: l10n.tokenAccountDetailMint,
                address: account.mint.value,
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
          const SizedBox(height: _groupSpacing),
          Semantics(
            header: true,
            child: TokenFieldLabel(l10n.tokenProgramHeading),
          ),
          TokenProgramTile(
            programId: account.program.programId,
            fallbackTitle: l10n.programDetailTitle,
          ),
        ],
      ),
    );
  }
}
