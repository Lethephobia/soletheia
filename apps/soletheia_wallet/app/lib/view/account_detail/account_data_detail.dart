import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class AccountDataDetail extends StatelessWidget {
  const AccountDataDetail({super.key, required this.account});

  final Account account;
  static const _padding = EdgeInsets.all(16);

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
            TokenDetailField(
              label: l10n.accountDetailBalance,
              value: Text(
                l10n.tokenAmountWithSymbol(
                  account.lamports.toSol().toDecimalString(),
                  'SOL',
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
