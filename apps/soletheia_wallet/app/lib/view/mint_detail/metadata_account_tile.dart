import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';
import '../../token.dart';

class MetadataAccountTile extends StatelessWidget {
  const MetadataAccountTile({
    super.key,
    required this.mint,
    required this.source,
  });

  final MintAccountAddress mint;
  final TokenMetadataSource source;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = source.address.toBase58();
    return TokenDetailTile(
      title: Text(switch (source) {
        MetadataPointerSource() => l10n.tokenMetadataPointer,
        MetaplexSource() => l10n.tokenMetaplexPda,
      }),
      subtitle: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () {
        MetadataAccountDetailRoute(
          mint: mint.value.toBase58(),
          metadataAddress: address,
        ).go(context);
      },
    );
  }
}
