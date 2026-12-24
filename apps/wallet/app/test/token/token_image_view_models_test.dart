import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/nft/nft_artwork_view_model.dart';
import 'package:soletheia/token/token_avatar_view_model.dart';
import 'package:soletheia/token/token_image.dart';

void main() {
  test(
    'an avatar and NFT share an image until the last view is disposed',
    () async {
      final uri = TokenImageUri(Uri.https('example.test', '/image.png'));
      final image = NetworkImage(uri.value.toString());
      var reads = 0;
      var disposals = 0;
      final container = ProviderContainer.test(
        overrides: [
          tokenImageProvider.overrideWith((ref, requested) {
            expect(requested, uri);
            reads++;
            ref.onDispose(() => disposals++);
            return image;
          }),
        ],
      );
      final nft = Nft(
        ownership: NftOwnership(owner: AccountAddress.fromBase58('1' * 32)),
        id: NftAssetId(AccountAddress.fromBase58('1' * 32)),
        standard: const NftStandard.core(),
        image: uri,
      );
      final avatar = container.listen(
        tokenAvatarViewModelProvider(uri, cacheWidth: 72),
        (_, _) {},
      );
      final artwork = container.listen(
        nftArtworkViewModelProvider(nft),
        (_, _) {},
      );
      final resized = avatar.read() as ResizeImage;
      expect(resized.imageProvider, same(image));
      expect(resized.width, 72);
      expect(artwork.read(), same(image));
      expect(reads, 1);
      avatar.close();
      await container.pump();
      expect(disposals, 0);
      artwork.close();
      await container.pump();
      expect(disposals, 1);
    },
  );
}
