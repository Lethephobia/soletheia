import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/nft.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/nft_detail/nft_detail_view.dart';
import 'package:soletheia/view/token_list/nft_tile.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/test_token2022_nft_standard.dart';
import '../../support/wallet_account_test_container.dart';

class _Nfts implements NftReader {
  final owners = <AccountAddress>[];
  final watches = <StreamController<List<Nft>>>[];

  @override
  Stream<List<Nft>> watchByOwner(AccountAddress owner) {
    owners.add(owner);
    final controller = StreamController<List<Nft>>();
    watches.add(controller);
    return controller.stream;
  }
}

class _Metadata implements TokenOffchainMetadataReader {
  final requests = <TokenMetadataUri>[];

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    requests.add(uri);
    return const TokenOffchainMetadata(
      json: TokenMetadataJson('{"description":"An early study."}'),
      description: TokenDescription('An early study.'),
      attributes: [
        TokenMetadataAttribute(
          traitType: TokenTraitType('Palette'),
          value: TokenTraitValue('Violet'),
        ),
      ],
    );
  }
}

void main() {
  final first = AccountAddress(Uint8List(32)..first = 1);
  final second = AccountAddress(Uint8List(32)..first = 2);
  final ownership = NftOwnership(
    owner: AccountAddress(Uint8List(32)..first = 9),
  );
  final nft = Nft(
    ownership: ownership,
    id: NftAssetId(first),
    standard: const NftStandard.core(),
  );
  late TestWalletAccountRepository accounts;

  setUp(() async {
    accounts = TestWalletAccountRepository();
    for (final address in [first, second]) {
      await accounts.save(
        const TestUnitOfWork(),
        WalletAccount(address: address),
      );
    }
  });

  for (final width in [390.0, 1320.0]) {
    testWidgets('shows artwork, collection and asset details at ${width}dp', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final reader = _Nfts();
      final metadata = _Metadata();
      final container = await walletAccountTestContainer(
        repository: accounts,
        nftReader: (_) => reader,
        offchainReader: metadata,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await tester.tap(find.text('Non-fungible'));
      await tester.pump();
      final asset = nft.copyWith(
        name: const TokenName('Dawn #10000'),
        symbol: const TokenSymbol('DAWN'),
        grouping: [
          NftGrouping(
            groupKey: NftGroupKey.collection,
            collectionMetadata: NftCollection(
              address: AccountAddress(Uint8List(32)..first = 3),
              name: const NftCollectionName('First Light'),
            ),
          ),
        ],
        standard: NftStandard.bubblegum(
          tree: second,
          leafId: const NftLeafId(42),
          compression: const NftCompression(compressed: true),
        ),
        uri: TokenMetadataUri.tryParse('https://example.test/metadata.json'),
      );
      final other = Nft(
        ownership: ownership,
        id: NftAssetId(second),
        name: const TokenName('Untitled'),
        grouping: [
          NftGrouping(
            groupKey: NftGroupKey.collection,
            collectionMetadata: NftCollection(
              address: AccountAddress(Uint8List(32)..first = 4),
            ),
          ),
        ],
        standard: testToken2022NftStandard(
          mint: second,
          owner: ownership.owner,
        ),
      );
      reader.watches.single.add([asset, other]);
      await tester.pumpAndSettle();
      expect(find.text('Dawn #10000'), findsOneWidget);
      expect(find.text('First Light'), findsOneWidget);
      expect(find.text('DAWN'), findsNothing);
      expect(find.text('Token-2022'), findsNothing);
      expect(find.text('Untitled'), findsOneWidget);
      final card = find.byType(NftTile).first;
      expect(
        tester.getSize(find.byType(NftTile).last).height,
        tester.getSize(card).height,
      );
      expect(metadata.requests, isEmpty);
      final surface = find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.type == MaterialType.card,
        ),
      );
      expect(tester.widget<Material>(surface).elevation, greaterThan(0));
      final artwork = find.descendant(
        of: card,
        matching: find.byType(NftArtwork),
      );
      final size = tester.getSize(artwork);
      expect(size.height, size.width);
      expect(
        tester.getBottomLeft(artwork).dy,
        lessThan(tester.getTopLeft(find.text('Dawn #10000')).dy),
      );
      await tester.tapAt(tester.getCenter(artwork));
      await tester.pumpAndSettle();
      final detail = find.byType(NftDetailView);
      Finder field(String text) =>
          find.descendant(of: detail, matching: find.text(text));
      expect(field('Dawn #10000'), findsOneWidget);
      expect(field('First Light'), findsOneWidget);
      expect(field('DAWN'), findsOneWidget);
      final appBar = find.descendant(of: detail, matching: find.byType(AppBar));
      expect(
        find.descendant(of: appBar, matching: find.text('DAWN')),
        findsOneWidget,
      );
      expect(field('Symbol'), findsNothing);
      final title = tester.getRect(field('Dawn #10000'));
      final subtitle = tester.getRect(field('DAWN'));
      expect(subtitle.left, title.left);
      expect(subtitle.top, greaterThanOrEqualTo(title.bottom));
      expect(subtitle.bottom, lessThanOrEqualTo(tester.getRect(appBar).bottom));
      expect(field('An early study.'), findsOneWidget);
      expect(field('Bubblegum'), findsOneWidget);
      expect(field('Asset ID'), findsOneWidget);
      expect(field(first.toBase58()), findsOneWidget);
      expect(field('Owner'), findsOneWidget);
      expect(field(ownership.owner.toBase58()), findsOneWidget);
      expect(field('Owner program'), findsNothing);
      expect(field('Merkle tree'), findsOneWidget);
      expect(field(second.toBase58()), findsOneWidget);
      expect(field('Leaf ID'), findsOneWidget);
      expect(field('42'), findsOneWidget);
      expect(field('Palette'), findsOneWidget);
      expect(field('Violet'), findsOneWidget);
      expect(field('https://example.test/metadata.json'), findsOneWidget);
      expect(find.byTooltip('Copy asset ID'), findsOneWidget);
      expect(metadata.requests, [asset.uri]);
      expect(reader.owners, hasLength(1));
      final preview = find.descendant(
        of: detail,
        matching: find.byType(NftArtwork),
      );
      expect(tester.widget<NftArtwork>(preview).fit, BoxFit.contain);
      if (width == 390) {
        expect(find.byType(NftTile), findsNothing);
        expect(
          tester.getTopLeft(field('An early study.')).dy,
          greaterThan(tester.getBottomLeft(preview).dy),
        );
        reader.watches.single.add([asset.copyWith(name: null), other]);
        await tester.pumpAndSettle();
        expect(field('DAWN'), findsOneWidget);
        expect(field('Dawn #10000'), findsNothing);
        reader.watches.single.add([
          asset.copyWith(name: const TokenName('DAWN')),
          other,
        ]);
        await tester.pumpAndSettle();
        expect(field('DAWN'), findsOneWidget);
      } else {
        expect(tester.widget<NftTile>(card).selected, isTrue);
        expect(tester.widget<Material>(surface).elevation, greaterThan(0));
        expect(
          tester.getTopLeft(field('An early study.')).dx,
          greaterThan(tester.getTopRight(preview).dx),
        );
        await tester.tap(find.text('Untitled'));
        await tester.pumpAndSettle();
        expect(field('Token-2022'), findsOneWidget);
        expect(field('DAWN'), findsNothing);
        expect(field('Untitled'), findsOneWidget);
        expect(field('Owner program'), findsOneWidget);
        expect(field(TokenProgram.token2022.programId), findsOneWidget);
        expect(field('Merkle tree'), findsNothing);
        expect(field('First Light'), findsNothing);
        expect(field('42'), findsNothing);
      }
      reader.watches.single.addError(const InvalidNftReaderResponse());
      await tester.pump();
      await tester.pump();
      expect(field('Asset ID'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      reader.watches.single.add([asset, other]);
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(metadata.requests, hasLength(1));
    });
  }

  testWidgets(
    'keeps long NFT names and symbols within the gallery and detail app bar at large text sizes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final reader = _Nfts();
      final container = await walletAccountTestContainer(
        repository: accounts,
        nftReader: (_) => reader,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await tester.tap(find.text('Non-fungible'));
      await tester.pump();
      const longName = 'A particularly long collectible title #10000';
      const longSymbol = 'LONGCOLLECTIBLESYMBOL';
      reader.watches.single.add([
        nft.copyWith(
          name: const TokenName(longName),
          symbol: const TokenSymbol(longSymbol),
        ),
        nft.copyWith(id: NftAssetId(second), symbol: const TokenSymbol('ART')),
      ]);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final tooltip = find.ancestor(
        of: find.text(longName),
        matching: find.byType(Tooltip),
      );
      expect(tester.widget<Tooltip>(tooltip).message, longName);
      expect(
        tester.widget<Text>(find.text(longName)).overflow,
        TextOverflow.ellipsis,
      );
      expect(find.text('Metaplex Core'), findsNothing);
      expect(find.text('ART'), findsOneWidget);
      final card = find.byType(NftTile).first;
      expect(
        tester.getSize(find.byType(NftTile).last).height,
        tester.getSize(card).height,
      );
      expect(
        tester.widget<Text>(find.text(longSymbol)).overflow,
        TextOverflow.ellipsis,
      );
      expect(
        tester.getBottomLeft(find.text(longSymbol)).dy,
        lessThan(tester.getBottomLeft(card).dy),
      );

      await tester.tap(card);
      await tester.pumpAndSettle();
      final appBar = find.descendant(
        of: find.byType(NftDetailView),
        matching: find.byType(AppBar),
      );
      for (final value in [longName, longSymbol]) {
        final text = find.descendant(of: appBar, matching: find.text(value));
        expect(tester.widget<Text>(text).overflow, TextOverflow.ellipsis);
        expect(
          tester.getRect(appBar).intersect(tester.getRect(text)),
          tester.getRect(text),
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'isolates the NFT stream by owner, cluster, and effective endpoint',
    (tester) async {
      final mainnet = _Nfts();
      final devnet = _Nfts();
      final container = await walletAccountTestContainer(
        repository: accounts,
        nftReader: (endpoint) {
          return endpoint == Cluster.mainnet.defaultEndpoint ? mainnet : devnet;
        },
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await tester.tap(find.text('Non-fungible'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      mainnet.watches.single.add([nft]);
      await tester.pumpAndSettle();
      expect(find.text(first.toBase58()), findsOneWidget);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      await container
          .read(currentWalletAccountAddressProvider.notifier)
          .select(second);
      await tester.pump();
      await tester.pump();
      expect(find.text(first.toBase58()), findsNothing);
      expect(mainnet.owners, [first, second]);
      expect(mainnet.watches.first.hasListener, isFalse);
      mainnet.watches.first.add([nft]);
      mainnet.watches.last.add([]);
      await tester.pumpAndSettle();
      expect(find.text('No NFTs.'), findsOneWidget);
      // Both clusters deliberately use the same URL.
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(Cluster.devnet, Cluster.mainnet.defaultEndpoint);
      await tester.pumpAndSettle();
      expect(mainnet.owners, [first, second]);
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await tester.pump();
      await tester.pump();
      expect(mainnet.owners, [first, second, second]);
      expect(find.text('No NFTs.'), findsNothing);
      mainnet.watches.last.add([
        nft.copyWith(symbol: const TokenSymbol('ART')),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('ART'), findsOneWidget);
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(
            Cluster.devnet,
            RpcEndpoint(Uri.https('custom.test', '/rpc')),
          );
      await tester.pump();
      await tester.pump();
      expect(find.text('ART'), findsNothing);
      expect(devnet.owners, [second]);
      devnet.watches.single.add([]);
      await tester.pumpAndSettle();
      expect(find.text('No NFTs.'), findsOneWidget);
    },
  );

  testWidgets(
    'retries an initial error, keeps same-owner data on refresh errors, and removes transferred NFTs',
    (tester) async {
      final reader = _Nfts();
      final container = await walletAccountTestContainer(
        repository: accounts,
        nftReader: (_) => reader,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await tester.tap(find.text('Non-fungible'));
      await tester.pump();
      reader.watches.single.addError(const InvalidNftReaderResponse());
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('No NFTs.'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.pump();
      expect(reader.watches, hasLength(2));
      final asset = nft.copyWith(name: const TokenName('Genesis'));
      reader.watches.last.add([asset]);
      await tester.pumpAndSettle();
      final before = tester.getRect(find.byType(NftTile));
      reader.watches.last.addError(const InvalidNftReaderResponse());
      await tester.pump();
      await tester.pump();
      expect(find.text('Genesis'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      final bar = tester.getRect(find.byType(LinearProgressIndicator));
      expect(bar.top, tester.getRect(find.byType(TabBar)).bottom);
      expect(bar.bottom, lessThan(before.top));
      expect(tester.getRect(find.byType(NftTile)), before);
      reader.watches.last.add([asset]);
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await tester.tap(find.text('Genesis'));
      await tester.pumpAndSettle();
      expect(
        container.read(routerProvider).state.uri.path,
        NftDetailRoute(assetId: first.toBase58()).location,
      );
      final path = container.read(routerProvider).state.uri.path;
      for (final address in [ownership.owner, NftStandard.coreProgram]) {
        final tile = find.text(address.toBase58());
        await tester.ensureVisible(tile);
        await tester.pumpAndSettle();
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(
          container.read(routerProvider).state.uri.path,
          '$path/account/${address.toBase58()}',
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(container.read(routerProvider).state.uri.path, path);
      }
      reader.watches.last.add([]);
      await tester.pumpAndSettle();
      expect(find.text('Genesis'), findsNothing);
      expect(find.text('NFT not found in this account.'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('No NFTs.'), findsOneWidget);
    },
  );
}
