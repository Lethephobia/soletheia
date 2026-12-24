import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final id = NftAssetId(AccountAddress(Uint8List(32)..last = 1));
  final owner = AccountAddress(Uint8List(32)..last = 2);
  final asset = Nft(
    id: id,
    ownership: NftOwnership(owner: owner),
    standard: const NftStandard.core(),
  );

  test('derives account references only from the current standard', () {
    final mint = asset.copyWith(
      standard: NftStandard.tokenMetadata(
        tokenInfo: NftTokenInfo(tokenProgram: TokenProgram.original.address),
        supply: const NftSupply(editionNumber: NftEditionNumber(12)),
      ),
    );
    expect(mint.mintAddress?.value, id.value);
    expect(mint.ownerProgram, TokenProgram.original.address);

    final leaf = mint.copyWith(
      standard: NftStandard.bubblegum(
        tree: AccountAddress(Uint8List(32)..last = 3),
        leafId: const NftLeafId(12),
        compression: const NftCompression(compressed: true),
      ),
    );
    expect(leaf.owner, owner);
    expect(leaf.mintAddress, isNull);
    expect(leaf.ownerProgram, isNull);

    final core = leaf.copyWith(standard: const NftStandard.core());
    expect(core, asset);
    expect(core.mintAddress, isNull);
    expect(core.ownerProgram, NftStandard.coreProgram);
  });

  test('a raw creator list can be missing or explicitly empty', () {
    final tree = AccountAddress(Uint8List(32)..last = 4);
    final standard = NftStandard.bubblegum(
      tree: tree,
      leafId: const NftLeafId(0),
      compression: const NftCompression(compressed: true),
    ) as BubblegumNftStandard;
    final inherited = standard.copyWith(creatorsRaw: const []);
    expect(standard.creatorsRaw, isNull);
    expect(inherited.creatorsRaw, isEmpty);
    expect(standard, isNot(inherited));
  });

  test('group keys preserve unknown values without selecting a collection', () {
    final collection = NftCollection(address: id.value);
    final grouped = asset.copyWith(
      grouping: [
        NftGrouping(
          groupKey: const NftGroupKey('unknown'),
          collectionMetadata: collection,
        ),
      ],
    );
    expect(grouped.grouping.single.groupKey.value, 'unknown');
    expect(grouped.collection, isNull);
    expect(
      asset
          .copyWith(
            grouping: [
              NftGrouping(
                groupKey: const NftGroupKey('collection'),
                collectionMetadata: collection,
              ),
            ],
          )
          .collection,
      collection,
    );
  });
}
