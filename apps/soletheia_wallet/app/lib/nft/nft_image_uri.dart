import 'package:application/inscription.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/token_offchain_metadata.dart';

part 'nft_image_uri.g.dart';

@riverpod
TokenImageUri? nftImageUri(Ref ref, Nft nft) {
  final metadata = nft.metadataUri;
  if (nft.imageUri == null &&
      metadata != null &&
      InscriptionReference.recognizes(metadata.value)) {
    return ref
        .watch(tokenOffchainMetadataProvider(metadata))
        .asData
        ?.value
        .image;
  }
  return nft.imageUri;
}
