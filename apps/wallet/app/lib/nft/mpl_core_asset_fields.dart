import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../account.dart';
import '../l10n.dart';
import '../responsive.dart';
import '../token.dart';

class MplCoreAssetFields extends StatelessWidget {
  const MplCoreAssetFields(this.asset, {super.key});

  final MplCoreAssetAccount asset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailSection(
      spacing: 16,
      children: [
        switch (asset.updateAuthority) {
          MplCoreUpdateAuthorityCollection(:final value) => TokenDetailField(
            label: l10n.mplCoreAssetCollectionAuthority,
            value: AccountListTile(address: value),
          ),
          MplCoreUpdateAuthorityAddress(:final value) => TokenAuthorityField(
            label: l10n.mplCoreAssetUpdateAuthority,
            authority: value,
          ),
          MplCoreUpdateAuthorityNone() => TokenAuthorityField(
            label: l10n.mplCoreAssetUpdateAuthority,
            authority: null,
          ),
        },
        if (asset.seq case final seq?)
          TokenDetailField(
            label: l10n.mplCoreAssetSequence,
            value: DetailValueText(
              formatDecimal(seq.value.toString(), l10n.localeName),
            ),
          ),
        TokenDetailField(
          label: l10n.accountDetailSpace,
          value: DetailValueText.numbers(
            l10n.accountDataBytes(asset.data.space),
          ),
        ),
      ],
    );
  }
}
