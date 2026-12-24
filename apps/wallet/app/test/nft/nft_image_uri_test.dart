import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/nft/nft_image_uri.dart';
import 'package:soletheia/token.dart';

import '../support/test_token2022_nft_standard.dart';

void main() {
  test('resolves an inscription when DAS has no image and preserves a supplied image', () async {
    final metadata = TokenMetadataUri.tryParse(
      'https://igw.metaplex.com/devnet/5qbg8ACDT7xgLuMXUkXoiKU1u2KyLwMU81qPHNUsSmL4',
    )!;
    final image = TokenImageUri(
      Uri.https(
        'igw.metaplex.com',
        '/devnet/bkJLHtSgWVjAvNH2QxESfUpH5sUozgeDPhht8DnCD3b',
      ),
    );
    final owner = AccountAddress.fromBase58('1' * 32);
    final mint = AccountAddress.fromBase58('11111111111111111111111111111112');
    final nft = Nft(
      ownership: NftOwnership(owner: owner),
      id: NftAssetId(mint),
      standard: testToken2022NftStandard(mint: mint, owner: owner),
      uri: metadata,
    );
    var reads = 0;
    final container = ProviderContainer.test(
      overrides: [
        tokenOffchainMetadataProvider.overrideWith((ref, uri) async {
          expect(uri, metadata);
          reads++;
          return TokenOffchainMetadata(
            json: TokenMetadataJson('{"image":"${image.value}"}'),
            image: image,
          );
        }),
      ],
    );
    final indexed = nft.copyWith(image: image);
    expect(container.read(nftImageUriProvider(indexed)), image);
    expect(reads, 0);
    final selected = container.listen(nftImageUriProvider(nft), (_, _) {});
    await container.read(tokenOffchainMetadataProvider(metadata).future);
    expect(selected.read(), image);
    expect(reads, 1);
  });
}
