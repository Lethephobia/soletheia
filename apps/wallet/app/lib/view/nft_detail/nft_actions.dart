import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../button_group.dart';
import '../../l10n.dart';
import '../../routing/token_list.dart';

class NftActions extends StatelessWidget {
  const NftActions({super.key, required this.assetId, required this.canSend});

  final NftAssetId assetId;
  final bool canSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StandardButtonGroup(
      actions: [
        if (canSend)
          (
            onPressed: () {
              NftSendRoute(assetId: assetId.value.toBase58())
                  .push<void>(context);
            },
            icon: Icons.north_east,
            label: l10n.tokenSend,
          ),
        AccountActions.transactions(context),
      ],
    );
  }
}
