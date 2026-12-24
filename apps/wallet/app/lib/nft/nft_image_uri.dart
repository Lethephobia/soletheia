import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/token_offchain_metadata.dart';

part 'nft_image_uri.g.dart';

@riverpod
TokenImageUri? nftImageUri(Ref ref, Nft nft) {
  final metadata = nft.uri;
  if (nft.image != null || metadata == null) return nft.image;

  final uri = metadata.value;
  if (uri.host.isEmpty || !(uri.isScheme('https') || uri.isScheme('http'))) {
    return null;
  }
  return ref.watch(tokenOffchainMetadataProvider(metadata)).asData?.value.image;
}
