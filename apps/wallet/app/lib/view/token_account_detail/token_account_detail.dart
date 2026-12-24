import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'token_account_actions.dart';

class TokenAccountDetail extends StatelessWidget {
  const TokenAccountDetail({
    super.key,
    required this.account,
    required this.isOwned,
    required this.isCloseAuthority,
    required this.mint,
    required this.symbol,
  });

  static const _groupSpacing = 16.0;

  final TokenAccount account;
  final bool isOwned;
  final bool isCloseAuthority;
  final MintAccount? mint;
  final TokenSymbol? symbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final decimals = mint?.decimals;
    final reserve = account.isNative;
    return DetailPaneContent.sliver(
      padding: const EdgeInsets.all(_groupSpacing),
      sliver: SliverList.list(
        children: [
          TokenAccountActions(
            account: account,
            isOwned: isOwned,
            isCloseAuthority: isCloseAuthority,
            canBurn:
                mint?.isNonFungible == false &&
                account.amount.value > BigInt.zero &&
                account.canBurn(mint),
            canClose:
                account.canCloseWithCurrentAmount ||
                account.canTransferBeforeClose(mint) ||
                account.canBurnBeforeClose(mint),
            symbol: symbol,
          ),
          const SizedBox(height: _groupSpacing),
          TokenDetailSection(
            children: [
              TokenDetailAddressField(
                label: l10n.tokenAccountDetailAddress,
                address: account.address.value,
                copyTooltip: l10n.tokenAccountDetailCopyAddress,
                copiedMessage: l10n.tokenAccountDetailAddressCopied,
              ),
              TokenDetailField(
                label: decimals == null
                    ? l10n.tokenAccountDetailRawAmount
                    : l10n.tokenAccountDetailAmount,
                value: _amountLabel(context, account.amount),
              ),
              SolBalanceField(lamports: account.lamports),
              TokenDetailField(
                label: l10n.tokenAccountDetailIsNative,
                value: Text(
                  reserve == null
                      ? l10n.tokenAccountDetailNativeNo
                      : l10n.tokenAccountDetailNativeYes,
                ),
              ),
              if (reserve != null)
                TokenDetailField(
                  label: l10n.tokenAccountDetailRentExemptReserve,
                  value: SolAmountLabel(selectable: true, lamports: reserve),
                ),
              TokenDetailField(
                label: l10n.tokenAccountDetailOwner,
                value: AccountListTile(address: account.owner),
              ),
              TokenDetailField(
                label: l10n.tokenAccountDetailMint,
                value: AccountListTile(address: account.mint.value),
              ),
              TokenAuthorityField(
                label: l10n.tokenAccountDetailCloseAuthority,
                authority: account.closeAuthority,
              ),
            ],
          ),
          const SizedBox(height: _groupSpacing),
          Semantics(
            header: true,
            child: TokenFieldLabel(l10n.tokenProgramHeading),
          ),
          TokenProgramTile(programId: account.program.programId),
          const Divider(height: _groupSpacing * 2),
          TokenDetailSection(
            children: [
              TokenAuthorityField(
                label: l10n.tokenAccountDetailDelegate,
                authority: account.delegate,
              ),
              TokenDetailField(
                label: decimals == null
                    ? l10n.tokenAccountDetailRawDelegatedAmount
                    : l10n.tokenAccountDetailDelegatedAmount,
                value: _amountLabel(context, account.delegatedAmount),
              ),
            ],
          ),
        ],
      ),
    );
  }

  TokenAmountLabel _amountLabel(BuildContext context, TokenAmount amount) {
    final decimals = mint?.decimals;
    final theme = Theme.of(context);
    return TokenAmountLabel(
      selectable: true,
      amount: decimals == null
          ? amount.value.toString()
          : amount.toDecimalString(decimals),
      symbol: decimals == null ? null : symbol,
      symbolStyle: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
