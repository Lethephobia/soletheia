import 'package:application/nft.dart';
import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/token_image.dart';
import 'nft_image_uri.dart';

part 'nft_artwork_view_model.g.dart';

@riverpod
ImageProvider? nftArtworkViewModel(Ref ref, Nft nft) {
  final image = ref.watch(nftImageUriProvider(nft));
  if (image == null ||
      image.value.host.isEmpty ||
      !(image.value.isScheme('https') || image.value.isScheme('http'))) {
    return null;
  }
  return ref.watch(tokenImageProvider(image)).asData?.value;
}
