import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';

class MetadataAccountTile extends StatelessWidget {
  const MetadataAccountTile({
    super.key,
    required this.mint,
    required this.source,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));
  final MintAccountAddress mint;
  final TokenMetadataSource source;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = base58.encode(source.address.bytes);
    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: _radius),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(switch (source) {
          MetadataPointerSource() => l10n.tokenMetadataPointer,
          MetaplexSource() => l10n.tokenMetaplexPda,
        }),
        subtitle: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () {
          MetadataAccountDetailRoute(
            mint: base58.encode(mint.value.bytes),
            metadataAddress: address,
          ).go(context);
        },
      ),
    );
  }
}
