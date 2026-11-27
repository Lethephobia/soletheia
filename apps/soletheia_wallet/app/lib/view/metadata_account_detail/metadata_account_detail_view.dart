import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'metadata_account_detail.dart';

class MetadataAccountDetailView extends StatelessWidget {
  const MetadataAccountDetailView({
    super.key,
    required this.mint,
    required this.metadataAddress,
  });

  final String mint;
  final String metadataAddress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailScaffold(
      mint: mint,
      title: l10n.metadataAccountDetailTitle,
      sliverBuilder: (token, _) {
        final metadata = token.mintAccount.metadata;
        if (metadata == null ||
            base58.encode(metadata.source.address.bytes) != metadataAddress) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(l10n.tokenMetadataUnavailable)),
          );
        }
        return MetadataAccountDetail(metadata: metadata);
      },
    );
  }
}
