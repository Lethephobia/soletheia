import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/das.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:test/test.dart';

import '../../support/test_json_deserializer.dart';

class _Accounts implements TokenAccountReader {
  _Accounts(this.updates);
  final Stream<List<TokenAccount>> updates;
  AccountAddress? owner;

  @override
  Stream<List<TokenAccount>> watchByOwner(AccountAddress owner) {
    this.owner = owner;
    return updates;
  }
}

class _Mints implements MintAccountReader {
  final requests = <Set<MintAccountAddress>>[];
  final streams = <StreamController<Map<MintAccountAddress, MintAccount>>>[];

  @override
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  ) {
    requests.add(mints);
    final controller = StreamController<Map<MintAccountAddress, MintAccount>>();
    streams.add(controller);
    return controller.stream;
  }
}

void main() {
  AccountAddress address(int index) {
    return AccountAddress(Uint8List(32)..last = index);
  }

  final owner = address(1);
  final endpoint = Uri.parse('https://devnet.example/rpc');
  final pages = <int>[];

  setUp(pages.clear);

  Map<String, Object?> item(int id, String type) {
    return {
      'id': address(id).toBase58(),
      'interface': type,
      'ownership': {'owner': owner.toBase58()},
      'compression': {'compressed': false},
      'burnt': false,
    };
  }

  NftReader reader(
    FutureOr<Map<String, Object?>> Function(int page) respond, {
    TokenAccountReader? accountReader,
    MintAccountReader? mintReader,
    DasNftReaderConfig config = const DasNftReaderConfig(),
    void Function(Map<String, dynamic>)? inspectParams,
  }) {
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map;
      expect(request.url, endpoint);
      expect(request.method, 'POST');
      expect(body['method'], 'getAssetsByOwner');
      expect(body['jsonrpc'], '2.0');
      final params = body['params'] as Map<String, dynamic>;
      inspectParams?.call(params);
      expect(params['ownerAddress'], owner.toBase58());
      expect(params['sortBy'], {'sortBy': 'id', 'sortDirection': 'asc'});
      final page = params['page'] as int;
      expect(params['limit'], isPositive);
      pages.add(page);
      final response = await respond(page);
      return http.Response(
        jsonEncode({'jsonrpc': '2.0', 'id': body['id'], ...response}),
        200,
      );
    });
    addTearDown(client.close);
    return DasNftReader(
      JsonRpcClient(
        endpoint,
        deserializer: const TestJsonDeserializer(),
        client: client,
      ),
      accountReader: accountReader ?? _Accounts(Stream.value([])),
      mintReader: mintReader ?? _Mints(),
      config: config,
    );
  }

  Map<String, Object?> result(
    int page,
    List<Object?> items, {
    int limit = 1000,
  }) {
    return {
      'result': {
        'page': page,
        'limit': limit,
        'total': items.length,
        'items': items,
      },
    };
  }

  test(
    'reads ownership, creators, usage, collection, and print data',
    () async {
      final entry = {
        ...item(3, 'V1_PRINT'),
        'ownership': {
          'owner': owner.toBase58(),
          'ownership_model': 'token',
          'frozen': true,
          'non_transferable': false,
          'delegated': true,
          'delegate': address(8).toBase58(),
        },
        'authorities': [
          {
            'address': address(5).toBase58(),
            'scopes': ['full', 'metadata', 'extension', 'royalty'],
          },
        ],
        'grouping': [
          {'group_key': 'group', 'group_value': address(4).toBase58()},
          {
            'group_key': 'collection',
            'group_value': address(6).toBase58(),
            'verified': true,
            'collection_metadata': {
              'name': 'Dawn',
              'description': 'A collection',
              'symbol': 'DW',
              'image': 'ipfs://collection',
            },
          },
        ],
        'creators': [
          {'address': address(7).toBase58(), 'share': 100, 'verified': true},
        ],
        'royalty': {
          'royalty_model': 'creators',
          'target': address(9).toBase58(),
          'percent': 0.05,
          'basis_points': 500,
          'basis_points_raw': 65535,
          'inherited': true,
          'primary_sale_happened': false,
          'locked': true,
        },
        'uses': {'use_method': 'multiple', 'remaining': 0, 'total': 3},
        'supply': {
          'print_max_supply': 100,
          'print_current_supply': 5,
          'edition_nonce': 0,
          'edition_number': 4,
          'master_edition_mint': address(10).toBase58(),
        },
        'mutable': false,
        'last_indexed_slot': 901,
        'content': {
          r'$schema': 'https://example.org/nft.json',
          'metadata': {
            'attributes': [
              {'trait_type': 'Score', 'value': 0},
              {'trait_type': 'Rare', 'value': true},
              {'value': 'Original shape'},
            ],
          },
          'links': [
            {'external_url': 'https://example.org/art'},
            {'animation_url': 'ipfs://movie'},
          ],
          'files': [
            {
              'mime': 'image/png',
              'uri': 'ipfs://art',
              'cdn_uri': 'https://example.org/art.png',
            },
          ],
        },
      };
      final assets = await reader((page) => result(page, [entry]))
          .watchByOwner(owner)
          .first;
      final nft = assets.single;
      expect(nft.owner, owner);
      expect(nft.interface, NftInterface.v1Print);
      expect(nft.schema?.value, Uri.parse('https://example.org/nft.json'));
      expect(nft.ownerProgram, isNull);
      expect(
        nft.ownership,
        NftOwnership(
          owner: owner,
          ownershipModel: NftOwnershipModel.token,
          frozen: true,
          nonTransferable: false,
          delegated: true,
          delegate: address(8),
        ),
      );
      expect(nft.authorities.single.address, address(5));
      expect(
        nft.authorities.single.scopes,
        unorderedEquals(NftAuthorityScope.values),
      );
      expect(nft.grouping.first.groupKey, NftGroupKey.group);
      expect(nft.grouping.first.groupValue, address(4));
      expect(nft.collection?.address, address(6));
      expect(nft.collection?.symbol?.value, 'DW');
      expect(nft.collection?.description?.value, 'A collection');
      expect(nft.collection?.image?.value, Uri.parse('ipfs://collection'));
      expect(
        nft.creators.single,
        NftCreator(
          address: address(7),
          share: const NftCreatorShare(100),
          verified: true,
        ),
      );
      expect(
        nft.royalty,
        NftRoyalty(
          royaltyModel: NftRoyaltyModel.creators,
          target: address(9),
          percent: const NftRoyaltyPercent(0.05),
          basisPoints: const NftRoyaltyBasisPoints(500),
          basisPointsRaw: const NftRoyaltyBasisPoints(65535),
          inherited: true,
          primarySaleHappened: false,
          locked: true,
        ),
      );
      expect(
        nft.uses,
        const NftUses(
          useMethod: NftUseMethod.multiple,
          remaining: NftUseCount(0),
          total: NftUseCount(3),
        ),
      );
      expect(
        (nft.standard as TokenMetadataNftStandard).supply,
        NftSupply(
          printMaxSupply: const NftPrintSupply(100),
          printCurrentSupply: const NftPrintSupply(5),
          editionNonce: const NftEditionNonce(0),
          editionNumber: const NftEditionNumber(4),
          masterEditionMint: MintAccountAddress(address(10)),
        ),
      );
      expect(nft.mutable, isFalse);
      expect(nft.burnt, isFalse);
      expect(nft.lastIndexedSlot?.value, 901);
      expect(nft.attributes.map((attr) => attr.value.value), ['0', 'true']);
      expect(nft.externalUrl?.value, Uri.parse('https://example.org/art'));
      expect(nft.animationUrl?.value, Uri.parse('ipfs://movie'));
      expect(nft.image?.value, Uri.parse('ipfs://art'));
      expect(
        nft.files.single.cdnUri?.value,
        Uri.parse('https://example.org/art.png'),
      );
      expect(nft.assetData?.value, entry);
    },
  );

  test(
    'keeps Core plugins and compressed hashes without inventing a leaf account',
    () async {
      final service = reader((page) {
        return result(page, [
          {
            ...item(5, 'MplCoreAsset'),
            'plugins': {
              'Attributes': {
                'attribute_list': [
                  {'key': 'version', 'value': '1'},
                ],
              },
            },
            'external_plugins': [
              {'type': 'Oracle'},
            ],
            'unknown_plugins': [
              {'index': 1},
            ],
            'unknown_external_plugins': [
              {'index': 2},
            ],
            'mpl_core_info': {
              'plugins_json_version': 3,
              'num_minted': 15,
              'current_size': 12,
            },
            'is_agent': true,
            'agent_token': address(6).toBase58(),
            'asset_signer': address(7).toBase58(),
          },
          {
            ...item(8, 'MplBubblegumV2'),
            'creators_raw': [
              {
                'address': address(12).toBase58(),
                'share': 100,
                'verified': false,
              },
            ],
            'compression': {
              'tree': address(9).toBase58(),
              'leaf_id': 12,
              'eligible': false,
              'compressed': true,
              'data_hash': 'data',
              'creator_hash': 'creator',
              'collection_hash': 'collection',
              'asset_data_hash': 'asset data',
              'asset_hash': 'asset',
              'flags': 1,
              'seq': 42,
            },
            'token_info': {'token_program': TokenProgram.original.programId},
          },
        ]);
      });
      final assets = await service.watchByOwner(owner).first;
      final core = assets.first.standard as CoreNftStandard;
      expect(
        assets.first.ownerProgram?.toBase58(),
        'CoREENxT6tW1HoK8ypY1SxRMZTcVPm7R94rH4PZNhX7d',
      );
      expect(
        core.mplCoreInfo,
        const NftCoreInfo(
          pluginsJsonVersion: NftPluginsJsonVersion(3),
          numMinted: NftCollectionSize(15),
          currentSize: NftCollectionSize(12),
        ),
      );
      expect(core.isAgent, isTrue);
      expect(core.agentToken, address(6));
      expect(core.assetSigner, address(7));
      expect(core.externalPlugins.single.value['type'], 'Oracle');
      expect(core.unknownPlugins.single.value['index'], 1);
      expect(core.unknownExternalPlugins.single.value['index'], 2);
      final attrs = core.plugins!.value['Attributes']! as Map;
      final entries = attrs['attribute_list'] as List;
      expect(() => entries.clear(), throwsUnsupportedError);
      expect(
        () => (entries.single as Map)['value'] = '2',
        throwsUnsupportedError,
      );
      final leaf = assets.last;
      expect(leaf.owner, owner);
      expect(leaf.ownerProgram, isNull);
      final bubblegum = leaf.standard as BubblegumNftStandard;
      expect(bubblegum.tree, address(9));
      expect(bubblegum.leafId, const NftLeafId(12));
      expect(bubblegum.creatorsRaw, [
        NftCreator(
          address: address(12),
          share: const NftCreatorShare(100),
          verified: false,
        ),
      ]);
      expect(
        bubblegum.compression,
        const NftCompression(
          compressed: true,
          eligible: false,
          dataHash: NftHash('data'),
          creatorHash: NftHash('creator'),
          collectionHash: NftHash('collection'),
          assetDataHash: NftHash('asset data'),
          assetHash: NftHash('asset'),
          flags: NftCompressionFlags(1),
          seq: NftCompressionSequence(42),
        ),
      );
    },
  );

  test(
    'decodes optional token and inscription data and preserves unknown fields',
    () async {
      final service = reader((page) {
        return result(page, [
          {
            ...item(2, 'V1_NFT'),
            'token_info': {
              'symbol': 'T',
              'balance': 1,
              'supply': '18446744073709551615',
              'decimals': 0,
              'token_program': TokenProgram.original.programId,
              'associated_token_address': address(3).toBase58(),
              'mint_authority': address(4).toBase58(),
              'freeze_authority': address(5).toBase58(),
              'price_info': {
                'price_per_token': 2.25,
                'currency': 'USD',
                'total_price': 2.25,
              },
            },
            'mint_extensions': {'extra': true},
            'inscription': {
              'order': 4,
              'size': 200,
              'contentType': 'image/png',
              'encoding': 'base64',
              'validationHash': 'hash',
              'inscriptionDataAccount': address(6).toBase58(),
            },
            'spl20': {'p': 'spl-20', 'op': 'mint', 'tick': 'NFT', 'amt': '9'},
            'custom': {'test': 7},
          },
          {
            ...item(9, 'V1_NFT'),
            'token_info': {
              'token_program': 'bad',
              'decimals': 256,
              'supply': -1,
            },
            'creators': [
              {'address': 'bad'},
            ],
            'authorities': [
              {'address': 7},
            ],
          },
        ]);
      });
      final assets = await service.watchByOwner(owner).first;
      final nft = assets.first;
      final standard = nft.standard as TokenMetadataNftStandard;
      expect(nft.ownerProgram, TokenProgram.original.address);
      expect(nft.symbol?.value, 'T');
      expect(
        standard.tokenInfo?.supply?.value,
        BigInt.parse('18446744073709551615'),
      );
      expect(standard.tokenInfo?.balance?.value, BigInt.one);
      expect(standard.tokenInfo?.decimals?.value, 0);
      expect(
        standard.tokenInfo?.associatedTokenAddress,
        TokenAccountAddress(address(3)),
      );
      expect(standard.tokenInfo?.mintAuthority, address(4));
      expect(standard.tokenInfo?.freezeAuthority, address(5));
      expect(
        standard.tokenInfo?.priceInfo,
        const NftPriceInfo(
          currency: NftPriceCurrency('USD'),
          totalPrice: NftPrice(2.25),
          pricePerToken: NftPrice(2.25),
        ),
      );
      expect(standard.mintExtensions?.value['extra'], isTrue);
      expect(
        nft.inscription,
        NftInscription(
          order: const NftInscriptionOrder(4),
          size: const NftInscriptionSize(200),
          contentType: const TokenFileMimeType('image/png'),
          encoding: const NftInscriptionEncoding('base64'),
          validationHash: const NftHash('hash'),
          inscriptionDataAccount: address(6),
        ),
      );
      expect(
        nft.spl20,
        const NftSpl20(
          p: NftSpl20Protocol('spl-20'),
          op: NftSpl20Operation('mint'),
          tick: NftSpl20Ticker('NFT'),
          amt: NftSpl20Amount('9'),
        ),
      );
      expect(nft.assetData?.value['custom'], {'test': 7});
      expect(assets.last.ownerProgram, isNull);
      final partial = assets.last.standard as TokenMetadataNftStandard;
      expect(partial.tokenInfo?.decimals, isNull);
      expect(partial.tokenInfo?.supply, isNull);
      expect(assets.last.creators, isEmpty);
      expect(assets.last.authorities, isEmpty);
    },
  );

  test(
    'tracks SPL ownership changes without extra mint lookups or DAS calls',
    () {
      fakeAsync((time) {
        final updates = StreamController<List<TokenAccount>>();
        final mints = _Mints();
        final account = TokenAccount(
          lamports: Lamports(BigInt.zero),
          data: AccountData(Uint8List(0)),
          address: TokenAccountAddress(address(3)),
          owner: owner,
          program: TokenProgram.original,
          mint: MintAccountAddress(address(2)),
          amount: TokenAmount(BigInt.one),
          delegatedAmount: TokenAmount(BigInt.zero),
          isAssociated: true,
        );
        final snapshots = <List<Nft>>[];
        final subscription = reader(
          (page) => result(page, [item(2, 'V1_NFT')]),
          accountReader: _Accounts(updates.stream),
          mintReader: mints,
        ).watchByOwner(owner).listen(snapshots.add);
        updates.add([account]);
        time.flushMicrotasks();
        expect(
          snapshots.single.single.ownerProgram,
          TokenProgram.original.address,
        );
        expect(
          (snapshots.single.single.standard as TokenMetadataNftStandard)
              .tokenAccount,
          account,
        );
        final updated = account.copyWith(frozen: true, delegate: address(7));
        updates.add([updated]);
        updates.add([updated]);
        time.flushMicrotasks();
        expect(snapshots, hasLength(2));
        expect(snapshots.last.single.ownership.frozen, isTrue);
        expect(snapshots.last.single.ownership.delegated, isTrue);
        expect(snapshots.last.single.ownership.delegate, address(7));
        updates.add([updated.copyWith(amount: TokenAmount(BigInt.zero))]);
        time.flushMicrotasks();
        expect(
          (snapshots.last.single.standard as TokenMetadataNftStandard)
              .tokenAccount,
          isNull,
        );
        expect(snapshots.last.single.ownerProgram, isNull);
        expect(mints.requests, isEmpty);
        expect(pages, [1]);
        unawaited(subscription.cancel());
        time.flushMicrotasks();
      });
    },
  );

  test(
    'keeps Core collection and compression data for transfer resolution',
    () async {
      final service = reader(
        (page) => result(page, [
          {
            ...item(2, 'MplCoreAsset'),
            'grouping': [
              {
                'group_key': 'collection',
                'group_value': address(20).toBase58(),
              },
            ],
          },
          {
            ...item(3, 'MplCoreAsset'),
            'compression': {'compressed': true},
          },
        ]),
      );
      final assets = await service.watchByOwner(owner).first;
      const resolver = DefaultNftTransferResolver();
      expect(
        resolver.resolve(assets.first, owner: owner),
        NftTransferResolution.transferV1(
          asset: NftAssetId(address(2)),
          collection: address(20),
          authority: owner,
        ),
      );
      expect(
        resolver.resolve(assets.last, owner: owner),
        const NftTransferResolution.unavailable(
          NftTransferUnavailableReason.unsupportedStandard,
        ),
      );
    },
  );

  test('keeps the collection address independently of its name', () async {
    final service = reader(
      (page) {
        return result(page, [
          {
            ...item(2, 'MplCoreAsset'),
            'grouping': [
              {
                'group_key': 'other',
                'group_value': address(19).toBase58(),
                'collection_metadata': {'name': 'Other'},
              },
              {
                'group_key': 'collection',
                'group_value': address(20).toBase58(),
                'verified': true,
                'collection_metadata': {'name': ' Dawn '},
              },
            ],
          },
          {
            ...item(3, 'V1_NFT'),
            'grouping': [
              {
                'group_key': 'collection',
                'group_value': address(21).toBase58(),
                'verified': false,
                'collection_metadata': {'name': 'Unverified'},
              },
            ],
          },
          {
            ...item(4, 'V1_NFT'),
            'grouping': [
              {
                'group_key': 'collection',
                'group_value': address(22).toBase58(),
                'collection_metadata': {'name': '   '},
              },
            ],
          },
        ]);
      },
      inspectParams: (params) {
        expect(params['options'], {
          'showCollectionMetadata': true,
          'showUnverifiedCollections': true,
          'showInscription': true,
        });
      },
    );
    final assets = await service.watchByOwner(owner).first;
    expect(assets.map((asset) => asset.collection), [
      NftCollection(
        address: address(20),
        name: const NftCollectionName('Dawn'),
      ),
      null,
      NftCollection(address: address(22)),
    ]);
    expect(pages, [1]);
  });

  test(
    'ignores missing and invalid collection addresses without losing NFTs',
    () async {
      final service = reader((page) {
        return result(page, [
          for (final id in [2, 3])
            {
              ...item(id, 'V1_NFT'),
              'grouping': [
                {
                  'group_key': 'collection',
                  if (id == 3) 'group_value': 'invalid',
                  'collection_metadata': {'name': 'Dawn'},
                },
              ],
            },
        ]);
      });
      final assets = await service.watchByOwner(owner).first;
      expect(assets.map((asset) => asset.collection), [null, null]);
    },
  );

  test(
    'keeps the collection option when advanced options are unsupported',
    () async {
      final options = <Object?>[];
      final service = reader((page) {
        if (options.length == 1) {
          return {
            'error': {'code': -32602, 'message': 'Unknown option'},
          };
        }
        return result(page, [
          if (page == 1) item(2, 'V1_NFT'),
        ], limit: 1);
      }, inspectParams: (params) => options.add(params['options']));
      expect(await service.watchByOwner(owner).first, hasLength(1));
      expect(pages, [1, 1, 2]);
      expect(options.skip(1), everyElement({'showCollectionMetadata': true}));
    },
  );

  test(
    'falls back to basic DAS parameters for the rest of the watch',
    () async {
      final options = <Object?>[];
      final service = reader((page) {
        if (options.last != null) {
          return {
            'error': {'code': -32602, 'message': 'Unsupported options'},
          };
        }
        return result(page, [
          if (page == 1)
            {
              ...item(2, 'V1_NFT'),
              'grouping': [
                {
                  'group_key': 'collection',
                  'group_value': address(20).toBase58(),
                },
              ],
            },
        ], limit: 1);
      }, inspectParams: (params) => options.add(params['options']));
      final assets = await service.watchByOwner(owner).first;
      expect(assets.single.collection, NftCollection(address: address(20)));
      expect(pages, [1, 1, 1, 2]);
      expect(options, [
        {
          'showCollectionMetadata': true,
          'showUnverifiedCollections': true,
          'showInscription': true,
        },
        {'showCollectionMetadata': true},
        null,
        null,
      ]);
    },
  );

  test('returns mint-backed, Core and compressed assets with optional display metadata', () async {
    final service = reader((page) {
      return result(page, [
        {
          ...item(2, 'ProgrammableNFT'),
          'content': {
            'metadata': {
              'name': ' First ',
              'symbol': 'ONE',
              'description': 'Edition',
            },
            'json_uri': 'ipfs://metadata/1',
            'links': {'image': 'https://example.com/1.png'},
          },
        },
        item(3, 'MplCoreAsset'),
        {
          ...item(4, 'V1_NFT'),
          'compression': {
            'compressed': true,
            'tree': address(20).toBase58(),
            'leaf_id': 0,
          },
        },
        {
          ...item(5, 'MplBubblegumV2'),
          'compression': {
            'compressed': true,
            'tree': address(21).toBase58(),
            'leaf_id': 42,
          },
        },
        item(6, 'V1_PRINT'),
        item(7, 'LEGACY_NFT'),
        item(8, 'V2_NFT'),
        item(9, 'V1_NFT'),
      ]);
    });
    final assets = await service.watchByOwner(owner).first;
    expect(assets.map((a) => a.id.value), [
      for (var i = 2; i <= 9; i++) address(i),
    ]);
    expect(assets.map((a) => a.standard), [
      const NftStandard.tokenMetadata(
        tokenStandard: TokenMetadataNftKind.programmableNonFungible,
      ),
      const NftStandard.core(compression: NftCompression(compressed: false)),
      NftStandard.bubblegum(
        tree: address(20),
        leafId: const NftLeafId(0),
        compression: const NftCompression(compressed: true),
      ),
      NftStandard.bubblegum(
        tree: address(21),
        leafId: const NftLeafId(42),
        compression: const NftCompression(compressed: true),
      ),
      const NftStandard.tokenMetadata(
        tokenStandard: TokenMetadataNftKind.nonFungibleEdition,
      ),
      ...List.filled(3, const NftStandard.tokenMetadata()),
    ]);
    expect(assets.map((a) => a.mintAddress), [
      MintAccountAddress(address(2)),
      null,
      null,
      null,
      for (var i = 6; i <= 9; i++) MintAccountAddress(address(i)),
    ]);
    final first = assets.first;
    expect(first.name?.value, 'First');
    expect(first.symbol?.value, 'ONE');
    expect(first.description?.value, 'Edition');
    expect(first.uri?.value, Uri.parse('ipfs://metadata/1'));
    expect(first.image?.value, Uri.parse('https://example.com/1.png'));
    expect(assets[1].name, isNull);
    expect(assets[1].image, isNull);
  });

  test(
    'reads explicit Token Metadata kinds and keeps unknown kinds unspecified',
    () async {
      Map<String, Object?> asset(
        int id,
        String interface,
        String tokenStandard,
      ) {
        return {
          ...item(id, interface),
          'content': {
            'metadata': {'token_standard': tokenStandard},
          },
        };
      }

      final service = reader((page) {
        return result(page, [
          asset(2, 'V1_NFT', 'NonFungible'),
          asset(3, 'V1_NFT', 'NonFungibleEdition'),
          asset(4, 'V1_NFT', 'ProgrammableNonFungible'),
          asset(5, 'ProgrammableNFT', 'ProgrammableNonFungibleEdition'),
          asset(6, 'V1_NFT', 'UnknownStandard'),
          asset(7, 'V1_NFT', 'Fungible'),
          asset(8, 'V1_NFT', 'FungibleAsset'),
        ]);
      });
      final assets = await service.watchByOwner(owner).first;
      expect(assets.map((nft) => nft.standard), [
        const NftStandard.tokenMetadata(
          tokenStandard: TokenMetadataNftKind.nonFungible,
        ),
        const NftStandard.tokenMetadata(
          tokenStandard: TokenMetadataNftKind.nonFungibleEdition,
        ),
        const NftStandard.tokenMetadata(
          tokenStandard: TokenMetadataNftKind.programmableNonFungible,
        ),
        const NftStandard.tokenMetadata(
          tokenStandard: TokenMetadataNftKind.programmableNonFungibleEdition,
        ),
        const NftStandard.tokenMetadata(),
      ]);
    },
  );

  test(
    'rejects compressed NFTs with invalid or missing tree or leaf ID',
    () async {
      final tree = address(20).toBase58();
      for (final compression in [
        {'compressed': true, 'leaf_id': 0},
        {'compressed': true, 'tree': 'invalid', 'leaf_id': 0},
        {'compressed': true, 'tree': tree},
        {'compressed': true, 'tree': tree, 'leaf_id': -1},
        {'compressed': true, 'tree': tree, 'leaf_id': 1.5},
        {'compressed': false, 'tree': tree, 'leaf_id': 0},
      ]) {
        pages.clear();
        final service = reader((page) {
          return result(page, [
            {...item(2, 'MplBubblegumV2'), 'compression': compression},
          ]);
        });
        await expectLater(
          service.watchByOwner(owner).first,
          throwsA(isA<InvalidNftReaderResponse>()),
        );
      }
    },
  );

  test('uses the first image file when no usable image link exists', () async {
    final service = reader((page) {
      return result(page, [
        {
          ...item(2, 'MplCoreAsset'),
          'content': {
            'json_uri': 'relative.json',
            'metadata': {'name': '   '},
            'links': {'image': ''},
            'files': [
              {'mime': 'video/mp4', 'uri': 'https://example.com/video'},
              {'mime': 'image/png', 'uri': 'ipfs://collection/image.png'},
            ],
          },
        },
      ]);
    });
    final nft = (await service.watchByOwner(owner).first).single;
    expect(nft.name, isNull);
    expect(nft.uri, isNull);
    expect(nft.image?.value, Uri.parse('ipfs://collection/image.png'));
  });

  test('paginates using raw items and server limit even across fully filtered pages', () async {
    final service = reader((page) {
      return switch (page) {
        1 => result(page, [
          item(2, 'FungibleToken'),
          item(3, 'MplCoreCollection'),
          item(4, 'FungibleAsset'),
        ], limit: 3),
        2 => result(page, [
          {...item(5, 'V1_NFT'), 'burnt': true},
          {
            ...item(6, 'MplCoreAsset'),
            'ownership': {'owner': address(12).toBase58()},
          },
          item(7, 'V1_NFT'),
        ], limit: 3),
        3 => result(page, [
          item(7, 'V1_NFT'),
          item(8, 'MplCoreAsset'),
          item(9, 'Custom'),
        ], limit: 3),
        4 => result(page, [], limit: 3),
        _ => fail('Read past the final page'),
      };
    });
    final assets = await service.watchByOwner(owner).first;
    expect(pages, [1, 2, 3, 4]);
    expect(assets.map((nft) => nft.id.value), [address(7), address(8)]);
  });

  test('returns an empty list when the owner has no assets', () async {
    expect(
      await reader((page) => result(page, [])).watchByOwner(owner).first,
      isEmpty,
    );
    expect(pages, [1]);
  });

  test('emits the initial holdings, transfers and metadata changes only while subscribed', () {
    fakeAsync((time) {
      const interval = Duration(minutes: 1);
      final snapshots = <List<Nft>>[];
      final items = <Map<String, Object?>>[];
      final stream = reader((page) => result(page, items)).watchByOwner(owner);
      expect(pages, isEmpty);
      final subscription = stream.listen(snapshots.add);
      time.flushMicrotasks();
      expect(snapshots, [isEmpty]);

      items.add(item(2, 'MplCoreAsset'));
      time.elapse(const Duration(seconds: 59));
      expect(pages, [1]);
      time.elapse(const Duration(seconds: 1));
      final nft = snapshots.last.single;
      expect(nft.id, NftAssetId(address(2)));

      time.elapse(interval);
      items.single['content'] = {
        'metadata': {'name': 'New name'},
      };
      time.elapse(interval);
      final updatedData = NftProperties(items.single);
      items.clear();
      time.elapse(interval);
      expect(snapshots, [
        isEmpty,
        [nft],
        [
          nft.copyWith(
            name: const TokenName('New name'),
            assetData: updatedData,
          ),
        ],
        isEmpty,
      ]);

      unawaited(subscription.cancel());
      time.elapse(interval);
      expect(pages, [1, 1, 1, 1, 1]);
    });
  });

  test('retries all pages after a transient error and emits unchanged holdings on recovery', () {
    fakeAsync((time) {
      const interval = Duration(seconds: 5);
      var failSecondPage = false;
      final events = <Object>[];
      final service = reader((page) {
        if (page == 1) return result(page, [item(2, 'V1_NFT')], limit: 1);
        if (failSecondPage) throw http.ClientException('Network unavailable');
        return result(page, [item(3, 'MplCoreAsset')]);
      }, config: const DasNftReaderConfig(refreshInterval: interval));
      final subscription = service
          .watchByOwner(owner)
          .listen(events.add, onError: events.add);
      time.flushMicrotasks();
      final holdings = events.single as List<Nft>;
      expect(holdings.map((nft) => nft.id.value), [address(2), address(3)]);

      failSecondPage = true;
      time.elapse(interval);
      failSecondPage = false;
      time.elapse(interval * 2);
      expect(events, [holdings, isA<NftReadFailed>(), holdings]);
      expect(pages, [1, 2, 1, 2, 1, 2, 1, 2]);
      unawaited(subscription.cancel());
    });
  });

  test('stops DAS polling when unsupported and keeps the RPC watch alive', () {
    fakeAsync((time) {
      final events = <Object>[];
      final accounts = StreamController<List<TokenAccount>>();
      final mints = _Mints();
      final mint = MintAccount(
        lamports: Lamports(BigInt.zero),
        data: AccountData(Uint8List(0)),
        address: MintAccountAddress(address(11)),
        program: TokenProgram.token2022,
        decimals: TokenDecimals(0),
        supply: TokenAmount(BigInt.one),
        extensions: const [
          MintExtension.known(MintExtensionType.tokenMetadata),
        ],
      );
      final account = TokenAccount(
        lamports: Lamports(BigInt.zero),
        data: AccountData(Uint8List(0)),
        address: TokenAccountAddress(address(12)),
        owner: owner,
        mint: mint.address,
        program: mint.program,
        amount: TokenAmount(BigInt.one),
        delegatedAmount: TokenAmount(BigInt.zero),
        isAssociated: true,
      );
      var done = false;
      reader(
            (_) {
              return {
                'error': {'code': -32601, 'message': 'Method not found'},
              };
            },
            accountReader: _Accounts(accounts.stream),
            mintReader: mints,
          )
          .watchByOwner(owner)
          .listen(events.add, onError: events.add, onDone: () => done = true);
      accounts.add([]);
      time.elapse(const Duration(minutes: 2));
      expect(events, [isEmpty]);
      expect(done, isFalse);
      expect(pages, [1]);
      accounts.add([account]);
      time.flushMicrotasks();
      mints.streams.single.add({mint.address: mint});
      time.flushMicrotasks();
      final native = (events.last as List<Nft>).single;
      expect(native.mintAddress, mint.address);
      accounts.addError(const TokenAccountReadFailed());
      time.flushMicrotasks();
      expect(events.last, isA<NftReadFailed>());
      expect(mints.streams.single.hasListener, isFalse);
      accounts.add([account]);
      time.flushMicrotasks();
      mints.streams.last.add({mint.address: mint});
      time.flushMicrotasks();
      expect(events.last, [native]);
      accounts.add([]);
      time.flushMicrotasks();
      expect(events.last, isEmpty);
      unawaited(accounts.close());
      time.flushMicrotasks();
      expect(done, isTrue);
    });
  });

  test('watches positively owned Token-2022 candidates, merges by mint and releases subscriptions', () {
    fakeAsync((time) {
      const interval = Duration(seconds: 1);
      final items = [item(4, 'MplCoreAsset')];
      final accounts = StreamController<List<TokenAccount>>();
      final accountReader = _Accounts(accounts.stream);
      final mints = _Mints();
      final events = <Object>[];
      final sub = reader(
        (page) => result(page, items),
        accountReader: accountReader,
        mintReader: mints,
        config: const DasNftReaderConfig(refreshInterval: interval),
      ).watchByOwner(owner).listen(events.add, onError: events.add);
      final mint = MintAccount(
        lamports: Lamports(BigInt.zero),
        data: AccountData(Uint8List(0)),
        address: MintAccountAddress(address(2)),
        program: TokenProgram.token2022,
        decimals: TokenDecimals(0),
        supply: TokenAmount(BigInt.one),
        extensions: const [
          MintExtension.known(MintExtensionType.tokenMetadata),
        ],
        metadata: TokenMetadata(
          source: TokenMetadataSource.metadataPointer(
            address: address(2),
            owner: AccountAddress.fromBase58(TokenProgram.token2022.programId),
          ),
          name: const TokenName('Native'),
          symbol: const TokenSymbol('N'),
          uri: TokenMetadataUri.tryParse('ipfs://native'),
        ),
      );
      final account = TokenAccount(
        lamports: Lamports(BigInt.zero),
        data: AccountData(Uint8List(0)),
        address: TokenAccountAddress(address(3)),
        owner: owner,
        program: mint.program,
        mint: mint.address,
        amount: TokenAmount(BigInt.one),
        delegatedAmount: TokenAmount(BigInt.zero),
        isAssociated: false,
      );
      final empty = account.copyWith(
        mint: MintAccountAddress(address(8)),
        amount: TokenAmount(BigInt.zero),
      );
      final original = account.copyWith(
        mint: MintAccountAddress(address(9)),
        program: TokenProgram.original,
      );
      accounts.add([
        empty,
        original,
        account,
        account.copyWith(address: TokenAccountAddress(address(10))),
      ]);
      time.flushMicrotasks();
      expect(accountReader.owner, owner);
      expect(mints.requests.single, {mint.address});
      expect(events, isEmpty);
      mints.streams.single.add({
        mint.address: mint.copyWith(extensions: const []),
      });
      time.flushMicrotasks();
      final indexedOnly = events.single as List<Nft>;
      expect(
        indexedOnly.single.standard,
        const NftStandard.core(compression: NftCompression(compressed: false)),
      );

      mints.streams.single.add({mint.address: mint});
      time.flushMicrotasks();
      final native = (events.last as List<Nft>).last;
      expect(native.mintAddress, mint.address);
      final token2022 = native.standard as Token2022NftStandard;
      expect(native.owner, owner);
      expect(native.ownerProgram, TokenProgram.token2022.address);
      expect(token2022.mintAccount, mint);
      expect(token2022.tokenAccount, account);
      expect(native.ownership.nonTransferable, isFalse);
      expect(native.name, mint.metadata!.name);
      expect(native.symbol, mint.metadata!.symbol);
      expect(native.uri, mint.metadata!.uri);
      items.add({
        ...item(2, 'ProgrammableNFT'),
        'supply': {'edition_nonce': 0},
        'token_info': {
          'token_program': TokenProgram.token2022.programId,
          'decimals': 0,
        },
        'mint_extensions': {
          'metadata_pointer': {'metadata_address': address(2).toBase58()},
        },
      });
      time.elapse(interval);
      final merged = events.last as List<Nft>;
      expect(merged, hasLength(2));
      expect(merged.last.mintAddress, mint.address);
      final metadata = merged.last.standard as TokenMetadataNftStandard;
      expect(merged.last.ownerProgram, TokenProgram.token2022.address);
      expect(metadata.mintAccount, mint);
      expect(metadata.tokenAccount, account);
      expect(
        metadata.tokenStandard,
        TokenMetadataNftKind.programmableNonFungible,
      );
      expect(metadata.supply?.editionNonce, const NftEditionNonce(0));
      expect(metadata.tokenInfo?.decimals, TokenDecimals(0));
      expect(metadata.mintExtensions?.value['metadata_pointer'], {
        'metadata_address': address(2).toBase58(),
      });
      expect(merged.last.name, mint.metadata!.name);
      expect(merged.last.uri, mint.metadata!.uri);
      accounts.add([account]);
      time.elapse(interval);
      expect(events, hasLength(3));
      expect(mints.requests, hasLength(1));
      items.removeLast();
      time.elapse(interval);
      expect((events.last as List<Nft>).last, native);

      mints.streams.single.addError(
        MintAccountReadFailed(Exception('unavailable')),
      );
      time.elapse(interval);
      expect(events.last, isA<NftReadFailed>());
      mints.streams.single.add({mint.address: mint});
      time.flushMicrotasks();
      expect((events.last as List<Nft>).last, native);
      accounts.add([empty]);
      time.flushMicrotasks();
      expect(events.last, indexedOnly);
      expect(mints.streams.single.hasListener, isFalse);
      accounts.add([account]);
      time.flushMicrotasks();
      expect(mints.requests, hasLength(2));
      unawaited(sub.cancel());
      time.flushMicrotasks();
      expect(accounts.hasListener, isFalse);
      expect(mints.streams.last.hasListener, isFalse);
    });
  });

  test('never overlaps polls or starts another page after cancellation', () {
    fakeAsync((time) {
      const interval = Duration(milliseconds: 100);
      final pendingPage = Completer<Map<String, Object?>>();
      final service = reader(
        (_) => pendingPage.future,
        config: const DasNftReaderConfig(refreshInterval: interval),
      );
      final subscription = service
          .watchByOwner(owner)
          .listen((_) => fail('Unexpected holdings'));
      time.elapse(interval * 3);
      expect(pages, [1]);
      unawaited(subscription.cancel());
      pendingPage.complete(result(1, [item(2, 'V1_NFT')], limit: 1));
      time.elapse(interval * 3);
      expect(pages, [1]);
    });
  });

  test('reports DAS server errors other than method not found', () async {
    final service = reader((_) {
      return {
        'error': {'code': -32000, 'message': 'RPC error'},
      };
    });
    await expectLater(
      service.watchByOwner(owner).first,
      throwsA(isA<NftReadFailed>()),
    );
  });

  test('rejects invalid pages and invalid asset IDs instead of returning partial data', () async {
    for (final invalid in [
      {
        'result': {'page': 2, 'limit': 1},
      },
      result(1, []),
      result(2, [
        {...item(2, 'V1_NFT'), 'id': 'invalid-mint'},
      ]),
    ]) {
      pages.clear();
      final service = reader((page) {
        if (page == 1) return result(page, [item(2, 'V1_NFT')], limit: 1);
        return invalid;
      });
      await expectLater(
        service.watchByOwner(owner).first,
        throwsA(isA<InvalidNftReaderResponse>()),
      );
      expect(pages, [1, 2]);
    }
  });
}
