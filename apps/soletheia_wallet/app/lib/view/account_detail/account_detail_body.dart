import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class AccountDetailBody extends StatelessWidget {
  const AccountDetailBody({super.key, required this.account});

  final Account account;
  static const _padding = EdgeInsets.all(16);
  static const _signerSpacing = 4.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SliverPadding(
      padding: DetailPane.contentPaddingOf(context, _padding),
      sliver: SliverToBoxAdapter(
        child: TokenDetailSection(
          children: [
            TokenDetailAddressField(
              label: l10n.accountDetailAddress,
              address: account.address,
              copyTooltip: l10n.accountCopyAddress,
              copiedMessage: l10n.accountAddressCopied,
            ),
            if (account case DataAccountVariant(
              value: TokenMultisigAccountVariant(:final value),
            )) ...[
              TokenDetailField(
                label: l10n.accountMultisigRequiredSignatures,
                value: Text(
                  l10n.accountMultisigThreshold(
                    value.numRequiredSigners,
                    value.signers.length,
                  ),
                ),
              ),
              TokenDetailField(
                label: l10n.accountMultisigSigners,
                value: Column(
                  spacing: _signerSpacing,
                  children: [
                    for (final (index, signer) in value.signers.indexed)
                      AccountListTile(
                        address: signer,
                        isFirst: index == 0,
                        isLast: index == value.signers.length - 1,
                      ),
                  ],
                ),
              ),
            ],
            TokenDetailField(
              label: l10n.accountDetailBalance,
              value: Text(
                l10n.tokenAmountWithSymbol(
                  account.lamports.toSol().toDecimalString(),
                  l10n.tokenSolUnit,
                ),
              ),
            ),
            TokenDetailField(
              label: l10n.accountDetailSpace,
              value: Text(l10n.accountDataBytes(account.data.space)),
            ),
            TokenDetailField(
              label: l10n.accountDetailOwnerProgram,
              value: AccountListTile(address: account.owner),
            ),
          ],
        ),
      ),
    );
  }
}
