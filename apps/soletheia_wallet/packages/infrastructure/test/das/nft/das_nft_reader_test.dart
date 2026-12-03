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
  }) {
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map;
      expect(request.url, endpoint);
      expect(request.method, 'POST');
      expect(body['method'], 'getAssetsByOwner');
      expect(body['jsonrpc'], '2.0');
      final params = body['params'] as Map;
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
      JsonRpcClient(endpoint, client: client),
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
      const NftStandard.core(),
      NftStandard.bubblegum(tree: address(20), leafId: 0),
      NftStandard.bubblegum(tree: address(21), leafId: 42),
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
      items.clear();
      time.elapse(interval);
      expect(snapshots, [
        isEmpty,
        [nft],
        [nft.copyWith(name: const TokenName('New name'))],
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
      expect(indexedOnly.single.standard, const NftStandard.core());

      mints.streams.single.add({mint.address: mint});
      time.flushMicrotasks();
      final native = (events.last as List<Nft>).last;
      expect(native.mintAddress, mint.address);
      expect(native.standard, const NftStandard.token2022());
      expect(native.name, mint.metadata!.name);
      expect(native.symbol, mint.metadata!.symbol);
      expect(native.uri, mint.metadata!.uri);
      items.add(item(2, 'ProgrammableNFT'));
      time.elapse(interval);
      final merged = events.last as List<Nft>;
      expect(merged, hasLength(2));
      expect(merged.last.mintAddress, mint.address);
      expect(merged.last.standard, isA<TokenMetadataNftStandard>());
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
