import 'package:application/nft.dart';

import '../l10n.dart';

String nftStandardLabel(AppLocalizations l10n, NftStandard standard) {
  return switch (standard) {
    TokenMetadataNftStandard() => l10n.nftStandardTokenMetadata,
    Token2022NftStandard() => l10n.nftStandardToken2022,
    CoreNftStandard() => l10n.nftStandardCore,
    BubblegumNftStandard() => l10n.nftStandardBubblegum,
  };
}
