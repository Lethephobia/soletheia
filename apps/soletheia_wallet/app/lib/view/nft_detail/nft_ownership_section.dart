import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../token.dart';

class NftOwnershipSection extends StatelessWidget {
  const NftOwnershipSection(this.nft, {super.key});

  final Nft nft;

  static const _spacing = 16.0;
  static const _columnSpacing = 24.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ownership = nft.ownership;
    final (tokenAccount, associated) = switch (nft.standard) {
      Token2022NftStandard(:final tokenAccount) ||
      TokenMetadataNftStandard(
        tokenAccount: final tokenAccount?,
      ) => (tokenAccount.address, tokenAccount.isAssociated),
      TokenMetadataNftStandard(:final tokenInfo) => (
        tokenInfo?.associatedTokenAddress,
        true,
      ),
      CoreNftStandard() || BubblegumNftStandard() => (null, false),
    };
    final flags = [
      if (ownership.frozen case final frozen?) (l10n.nftDetailFrozen, frozen),
      if (ownership.delegated case final delegated?)
        (l10n.nftDetailDelegated, delegated),
      if (ownership.nonTransferable case final nonTransferable?)
        (l10n.nftDetailNonTransferable, nonTransferable),
    ];
    return TokenDetailSection(
      spacing: _spacing,
      children: [
        if (flags.isNotEmpty)
          Wrap(
            spacing: _columnSpacing,
            runSpacing: _spacing,
            children: [
              for (final (label, value) in flags)
                TokenDetailField(
                  label: label,
                  value: Text(value ? l10n.nftDetailYes : l10n.nftDetailNo),
                ),
            ],
          ),
        if (tokenAccount != null)
          TokenDetailField(
            label: associated
                ? l10n.nftDetailAssociatedTokenAccount
                : l10n.nftDetailTokenAccount,
            value: AccountListTile(address: tokenAccount.value),
          ),
        TokenDetailField(
          label: l10n.nftOwner,
          value: AccountListTile(address: nft.owner),
        ),
        if (ownership.delegate case final delegate?)
          TokenDetailField(
            label: l10n.nftDetailDelegate,
            value: AccountListTile(address: delegate),
          ),
      ],
    );
  }
}
