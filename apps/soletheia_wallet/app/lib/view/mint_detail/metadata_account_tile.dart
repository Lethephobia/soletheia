import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../routing/token_list.dart';
import '../../token.dart';

class MetadataAccountTile extends StatelessWidget {
  const MetadataAccountTile({
    super.key,
    required this.mint,
    required this.address,
  });

  final MintAccountAddress mint;
  final AccountAddress address;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (AccountDetailRoute.contains(context)) {
      if (address == mint.value) return Text(l10n.mintExtensionSelfPointer);
      return AccountListTile(address: address);
    }
    final metadataAddress = address.toBase58();
    return TokenDetailTile(
      title: Text(l10n.mintDetailMetadataAccountTile),
      subtitle: Text(
        metadataAddress,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () {
        MetadataAccountDetailRoute(
          mint: mint.value.toBase58(),
          metadataAddress: metadataAddress,
        ).go(context);
      },
    );
  }
}
