import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart' show AccountListTile, CopyableAddress;
import 'package:soletheia/app.dart';
import 'package:soletheia/button_group.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/nft.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/shell/account_transactions.dart';
import 'package:soletheia/view/nft_detail/nft_detail_view.dart';
import 'package:soletheia/view/token_list/nft_tile.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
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
  static const artworkUrl = 'https://example.test/artwork.png';
  final requests = <TokenMetadataUri>[];

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    requests.add(uri);
    return TokenOffchainMetadata(
      json: const TokenMetadataJson(
        '{"description":"An early study.","image":"$artworkUrl","symbol":"  ART  "}',
      ),
      symbol: const TokenSymbol('  ART  '),
      image: TokenImageUri(Uri.parse(artworkUrl)),
      description: const TokenDescription('An early study.'),
      attributes: const [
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

  Future<void> cacheArtwork(WidgetTester tester) async {
    const image = NetworkImage(_Metadata.artworkUrl);
    final artworkInfo = ImageInfo(
      image: (await tester.runAsync(createTestImage))!,
    );
    imageCache.putIfAbsent(
      image,
      () => OneFrameImageStreamCompleter(
        Future.value(artworkInfo),
      ),
    );
    addTearDown(() => imageCache.evict(image));
  }

  testWidgets(
    'NFT cards share artwork metadata and prefer collection and DAS labels',
    (tester) async {
      final reader = _Nfts();
      final metadata = _Metadata();
      await cacheArtwork(tester);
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
      final core = nft.copyWith(
        name: const TokenName('Aurora'),
        uri: TokenMetadataUri.tryParse('https://example.test/core.json'),
      );
      final token = nft.copyWith(
        id: NftAssetId(second),
        standard: testToken2022NftStandard(mint: second, owner: first),
        name: const TokenName('Sunrise'),
        image: TokenImageUri(Uri.parse(_Metadata.artworkUrl)),
        uri: TokenMetadataUri.tryParse('https://example.test/token.json'),
        symbol: const TokenSymbol('  SUN  '),
      );
      final assets = reader.watches.single;
      assets.add([core, token]);
      await tester.pumpAndSettle();
      expect(find.text('ART'), findsOneWidget);
      expect(find.text('SUN'), findsOneWidget);
      expect(metadata.requests, [core.uri]);

      assets.add([
        core,
        token.copyWith(
          symbol: null,
          grouping: [
            NftGrouping(
              groupKey: NftGroupKey.collection,
              collectionMetadata: NftCollection(
                address: ownership.owner,
                name: const NftCollectionName('Morning'),
              ),
            ),
          ],
        ),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Morning'), findsOneWidget);
      expect(metadata.requests, [core.uri]);

      assets.add([core, token.copyWith(symbol: const TokenSymbol('  '))]);
      await tester.pumpAndSettle();
      expect(find.text('ART'), findsNWidgets(2));
      expect(metadata.requests, [core.uri, token.uri]);
    },
  );

  for (final width in [390.0, 1320.0]) {
    testWidgets('shows ownership and asset details together at ${width}dp', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final reader = _Nfts();
      final metadata = _Metadata();
      await cacheArtwork(tester);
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
        id: NftAssetId(AccountAddress(Uint8List(32)..first = 5)),
        ownership: NftOwnership(
          owner: first,
          frozen: false,
          delegated: true,
          delegate: AccountAddress(Uint8List(32)..first = 6),
          nonTransferable: false,
        ),
        creators: [
          NftCreator(
            address: ownership.owner,
            share: const NftCreatorShare(100),
            verified: true,
          ),
        ],
        royalty: const NftRoyalty(basisPoints: NftRoyaltyBasisPoints(525)),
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
        ownership: NftOwnership(owner: first, nonTransferable: true),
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
          owner: first,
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
      expect(metadata.requests, [asset.uri]);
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
      final thumbnail = find.descendant(
        of: artwork,
        matching: find.byType(RawImage),
      );
      expect(tester.widget<RawImage>(thumbnail).image, isNotNull);
      final size = tester.getSize(artwork);
      expect(size.height, size.width);
      final clip = find.descendant(of: card, matching: find.byType(ClipRRect));
      expect(tester.getRect(clip), tester.getRect(artwork));
      expect(
        tester.widget<ClipRRect>(clip).borderRadius,
        const BorderRadius.vertical(bottom: Radius.circular(12)),
      );
      expect(
        tester.getBottomLeft(artwork).dy,
        lessThan(tester.getTopLeft(find.text('Dawn #10000')).dy),
      );
      await tester.tapAt(tester.getCenter(artwork));
      await tester.pumpAndSettle();
      final detail = find.byType(NftDetailView);
      Finder field(String text) =>
          find.descendant(of: detail, matching: findDetailText(text));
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
      final router = container.read(routerProvider);
      final path = NftDetailRoute(assetId: asset.id.value.toBase58()).location;
      expect(router.state.uri.path, path);
      expect(field('Receive'), findsNothing);
      expect(field('Send'), findsNothing);
      expect(field('Transactions'), findsNothing);
      expect(field('Swap'), findsNothing);
      expect(field('Bubblegum'), findsOneWidget);
      expect(field('SOL balance'), findsNothing);
      expect(field('Asset ID'), findsOneWidget);
      expect(field('An early study.'), findsOneWidget);
      expect(field('Owner'), findsOneWidget);
      expect(field(first.toBase58()), findsOneWidget);
      expect(field('Token account'), findsNothing);
      expect(field('Frozen'), findsOneWidget);
      expect(field('Delegated'), findsOneWidget);
      expect(field('Non-transferable'), findsOneWidget);
      expect(field('Delegate'), findsOneWidget);
      expect(field(asset.ownership.delegate!.toBase58()), findsOneWidget);
      expect(field('No'), findsNWidgets(2));
      expect(field('Yes'), findsOneWidget);
      final preview = find.descendant(
        of: detail,
        matching: find.byType(NftArtwork),
      );
      expect(tester.widget<NftArtwork>(preview).fit, BoxFit.contain);
      final fullImage = find.descendant(
        of: preview,
        matching: find.byType(RawImage),
      );
      expect(tester.widget<RawImage>(fullImage).image, isNotNull);
      if (width == 390) {
        expect(find.byType(NftTile), findsNothing);
        expect(find.byTooltip('Scan QR code'), findsNothing);
        expect(
          tester.getTopLeft(field('An early study.')).dy,
          greaterThan(tester.getBottomLeft(preview).dy),
        );
      } else {
        expect(tester.widget<NftTile>(card).selected, isTrue);
        expect(find.byTooltip('Scan QR code'), findsOneWidget);
        expect(tester.widget<Material>(surface).elevation, greaterThan(0));
        expect(
          tester.getTopLeft(field('An early study.')).dx,
          greaterThan(tester.getTopRight(preview).dx),
        );
      }
      expect(field(asset.id.value.toBase58()), findsOneWidget);
      expect(field('Owner program'), findsNothing);
      expect(field('Merkle tree address'), findsOneWidget);
      expect(field(second.toBase58()), findsOneWidget);
      expect(field('Leaf ID'), findsOneWidget);
      expect(field('42'), findsOneWidget);
      expect(field('Creator'), findsOneWidget);
      expect(field('Share: 100%'), findsOneWidget);
      expect(field('Verified'), findsOneWidget);
      expect(field('Royalty'), findsOneWidget);
      expect(field('5.25%'), findsOneWidget);
      expect(field('Palette'), findsOneWidget);
      expect(field('Violet'), findsOneWidget);
      expect(field('https://example.test/metadata.json'), findsOneWidget);
      expect(find.byTooltip('Copy asset ID'), findsOneWidget);
      expect(metadata.requests, [asset.uri]);
      expect(reader.owners, hasLength(1));
      if (width == 390) {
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
        await tester.tap(find.text('Untitled'));
        await tester.pumpAndSettle();
        expect(field('Token-2022'), findsOneWidget);
        expect(field('DAWN'), findsNothing);
        expect(field('Untitled'), findsOneWidget);
        expect(field('First Light'), findsNothing);
        expect(field('Send'), findsNothing);
        expect(field('Transactions'), findsOneWidget);
        expect(field('Receive'), findsNothing);
        expect(field('Non-transferable'), findsOneWidget);
        expect(field('Yes'), findsOneWidget);
        final standard = other.standard as Token2022NftStandard;
        final tokenAddress = standard.tokenAccount.address.value.toBase58();
        expect(field('Token account'), findsOneWidget);
        final tokenTile = field(tokenAddress);
        await tester.ensureVisible(tokenTile);
        await tester.pumpAndSettle();
        await tester.tap(tokenTile);
        await tester.pumpAndSettle();
        final otherPath = NftDetailRoute(assetId: second.toBase58()).location;
        expect(router.state.uri.path, '$otherPath/account/$tokenAddress');
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, otherPath);
        expect(field('Owner program'), findsOneWidget);
        expect(field(TokenProgram.token2022.programId), findsOneWidget);
        expect(field('Merkle tree address'), findsNothing);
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

  for (final (width, scoped) in [(390.0, false), (1320.0, true)]) {
    testWidgets('opens the NFT address history and returns at ${width}dp', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final reader = _Nfts();
      final container = await walletAccountTestContainer(
        repository: accounts,
        nftReader: (_) => reader,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final owner = scoped ? second : first;
      final asset = AccountAddress(Uint8List(32)..last = 17);
      final base = scoped
          ? '/tokens/account/${owner.toBase58()}/tokens'
          : '/tokens';
      final path = '$base/non-fungible/${asset.toBase58()}';
      router.go(path);
      await tester.pump();
      await tester.pump();
      reader.watches[reader.owners.indexOf(owner)].add([
        nft.copyWith(
          id: NftAssetId(asset),
          ownership: NftOwnership(owner: owner),
        ),
      ]);
      await tester.pumpAndSettle();
      final group = find.descendant(
        of: find.byType(NftDetailView),
        matching: find.byType(StandardButtonGroup),
      );
      final history = find.widgetWithText(FilledButton, 'Transactions');
      expect(find.descendant(of: group, matching: history), findsOneWidget);
      expect(
        find.descendant(of: group, matching: find.text('Tokens')),
        findsNothing,
      );
      final send = find.widgetWithText(FilledButton, 'Send');
      if (scoped) {
        expect(find.descendant(of: group, matching: send), findsNothing);
      } else {
        expect(tester.getSize(send).height, tester.getSize(history).height);
      }
      await tester.ensureVisible(history);
      await tester.tap(history);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '$path/transactions');
      final shell = tester.widget<AccountTransactionsShell>(
        find.byType(AccountTransactionsShell),
      );
      expect(shell.address, asset);
      expect(find.widgetWithText(Card, asset.toBase58()), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, path);
      expect(find.byType(NftDetailView), findsOneWidget);
    });
  }

  testWidgets(
    'shows the Core account balance, authority and traits on holdings',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1360, 1400);
      addTearDown(tester.view.reset);
      final reader = _Nfts();
      final chain = TestChainAccounts([]);
      final metadata = _Metadata();
      final uri = TokenMetadataUri.tryParse('https://example.test/core.json')!;
      final asset = MplCoreAssetAccount(
        address: nft.id,
        name: const TokenName('Fern #9'),
        owner: nft.owner,
        uri: uri,
        lamports: Lamports(BigInt.from(1000000000)),
        data: AccountData(Uint8List(123)),
        updateAuthority: MplCoreUpdateAuthority.collection(second),
        seq: MplCoreAssetSequence(BigInt.from(1234)),
      );
      chain.accounts[first] = Account.data(DataAccount.mplCoreAsset(asset));
      await cacheArtwork(tester);
      final container = await walletAccountTestContainer(
        repository: accounts,
        nftReader: (_) => reader,
        accountReader: (_) => chain,
        offchainReader: metadata,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      container
          .read(routerProvider)
          .go(NftDetailRoute(assetId: first.toBase58()).location);
      await tester.pump();
      await tester.pump();
      reader.watches.single.add([nft]);
      await tester.pumpAndSettle();
      final detail = find.byType(NftDetailView);
      Finder field(String label) =>
          find.descendant(of: detail, matching: findDetailText(label));
      expect(field('Fern #9'), findsOneWidget);
      expect(field('1 SOL'), findsOneWidget);
      expect(field('1,000,000,000 lamports'), findsOneWidget);
      expect(field('Update authority (collection)'), findsOneWidget);
      expect(field('1,234'), findsOneWidget);
      expect(field('123 bytes'), findsOneWidget);
      expect(field('Metadata URI'), findsOneWidget);
      expect(metadata.requests, [uri]);
      final image = find.descendant(
        of: detail,
        matching: find.byType(NftArtwork),
      );
      for (final width in [1360.0, 390.0, 1360.0]) {
        tester.view.physicalSize = Size(width, 1400);
        await tester.pumpAndSettle();
        final preview = tester.getRect(image);
        final balance = tester.getRect(field('SOL balance'));
        final trait = tester.getRect(field('Palette'));
        expect(trait.top, greaterThan(balance.bottom));
        if (width == 390) {
          expect(balance.top, greaterThan(preview.bottom));
        } else {
          expect(balance.left, greaterThan(preview.right));
          expect(trait.left, greaterThan(preview.right));
        }
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('shows one copyable asset ID without linking to the NFT itself', (
    tester,
  ) async {
    final reader = _Nfts();
    final chain = TestChainAccounts([]);
    final id = nft.id.value;
    final standard2022 = testToken2022NftStandard(
      mint: id,
      owner: nft.owner,
    ) as Token2022NftStandard;
    final mint = standard2022.mintAccount.copyWith(
      lamports: Lamports(BigInt.from(2000000000)),
      program: TokenProgram.original,
      extensions: const [],
      isMetaplexNft: true,
    );
    chain.accounts[id] = Account.data(DataAccount.mint(mint));
    final container = await walletAccountTestContainer(
      repository: accounts,
      nftReader: (_) => reader,
      accountReader: (_) => chain,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container
        .read(routerProvider)
        .go(NftDetailRoute(assetId: id.toBase58()).location);
    await tester.pump();
    await tester.pump();
    for (final standard in [
      const NftStandard.core(),
      const NftStandard.tokenMetadata(),
      NftStandard.tokenMetadata(
        mintAccount: mint.copyWith(lamports: Lamports(BigInt.from(3000000000))),
      ),
      standard2022,
    ]) {
      reader.watches.single.add([nft.copyWith(standard: standard)]);
      await tester.pumpAndSettle();
      final detail = find.byType(NftDetailView);
      expect(find.text('Asset ID'), findsOneWidget);
      expect(find.byTooltip('Copy asset ID'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Transactions'), findsOneWidget);
      expect(find.text('Mint'), findsNothing);
      final address = find.descendant(
        of: detail,
        matching: find.byType(CopyableAddress),
      );
      expect(tester.widget<CopyableAddress>(address).address, id.toBase58());
      final tiles = tester
          .widgetList<AccountListTile>(
            find.descendant(of: detail, matching: find.byType(AccountListTile)),
          )
          .map((tile) => tile.address);
      expect(tiles, isNot(contains(id)));
      expect(tiles, contains(nft.owner));
      if (standard case TokenMetadataNftStandard(:final mintAccount)) {
        expect(
          findDetailText(mintAccount == null ? '2 SOL' : '3 SOL'),
          findsOneWidget,
        );
      }
      if (standard case Token2022NftStandard(:final tokenAccount)) {
        expect(find.text('SOL balance'), findsOneWidget);
        expect(findDetailText('0 SOL'), findsOneWidget);
        expect(tiles, contains(tokenAccount.address.value));
      }
    }
  });

  testWidgets(
    'only shows Send for an unrestricted NFT of the selected wallet',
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
      final router = container.read(routerProvider);
      final path = NftDetailRoute(assetId: nft.id.value.toBase58()).location;
      router.go(path);
      await tester.pump();
      await tester.pump();
      final detail = find.byType(NftDetailView);
      final send = find.descendant(of: detail, matching: find.text('Send'));
      final asset = nft.copyWith(
        name: const TokenName('Genesis'),
        ownership: NftOwnership(owner: first),
        standard: testToken2022NftStandard(mint: first, owner: first),
      );
      for (final (snapshot, visible) in [
        (asset, true),
        (asset.copyWith(standard: const NftStandard.core()), true),
        (
          asset.copyWith(
            standard: const NftStandard.core(
              compression: NftCompression(compressed: true),
            ),
          ),
          false,
        ),
        (asset.copyWith(ownership: NftOwnership(owner: second)), false),
        (
          asset.copyWith(ownership: NftOwnership(owner: first, frozen: true)),
          false,
        ),
        (
          asset.copyWith(
            ownership: NftOwnership(owner: first, nonTransferable: true),
          ),
          false,
        ),
        (asset.copyWith(burnt: true), false),
        (asset, true),
      ]) {
        reader.watches.single.add([snapshot]);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);
        expect(find.widgetWithText(AppBar, 'Genesis'), findsOneWidget);
        expect(send, visible ? findsOneWidget : findsNothing);
        expect(
          find.descendant(of: detail, matching: find.text('Receive')),
          findsNothing,
        );
        expect(find.text('Asset ID'), findsOneWidget);
        expect(find.text('Owner'), findsOneWidget);
      }
      expect(reader.owners, [first]);
    },
  );

  testWidgets(
    'keeps a deep-linked NFT open across pane changes and returns to the grid',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final reader = _Nfts();
      final container = await walletAccountTestContainer(
        repository: accounts,
        nftReader: (_) => reader,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final assetPath = NftDetailRoute(assetId: first.toBase58()).location;
      router.go(assetPath);
      await tester.pump();
      await tester.pump();
      final associated = AccountAddress(Uint8List(32)..last = 7);
      reader.watches.single.add([
        nft.copyWith(
          name: const TokenName('Print #4'),
          standard: NftStandard.tokenMetadata(
            tokenStandard: TokenMetadataNftKind.nonFungibleEdition,
            supply: const NftSupply(editionNumber: NftEditionNumber(4)),
            tokenInfo: NftTokenInfo(
              associatedTokenAddress: TokenAccountAddress(associated),
            ),
          ),
          royalty: const NftRoyalty(percent: NftRoyaltyPercent(0.05)),
        ),
      ]);
      await tester.pumpAndSettle();
      for (final width in [390.0, 1320.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, assetPath);
        expect(find.byType(NftDetailView), findsOneWidget);
        expect(find.text('Non-fungible edition'), findsOneWidget);
        expect(find.text('Edition number'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(findDetailText('5%'), findsOneWidget);
        if (width == 1320) {
          expect(tester.widget<NftTile>(find.byType(NftTile)).selected, isTrue);
        } else {
          expect(find.byType(NftTile), findsNothing);
        }
      }
      expect(find.text('Associated token account'), findsOneWidget);
      expect(find.text(associated.toBase58()), findsOneWidget);
      expect(find.text('Frozen'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const TokenListRoute().location);
      expect(find.byType(NftDetailView), findsNothing);
      expect(find.byType(NftTile), findsOneWidget);
      expect(find.byTooltip('Scan QR code'), findsOneWidget);
      expect(reader.watches, hasLength(1));
    },
  );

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
      expect(find.widgetWithText(Tooltip, first.toBase58()), findsNothing);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      await container
          .read(currentWalletAccountAddressProvider.notifier)
          .select(second);
      await tester.pumpAndSettle();
      expect(find.text(first.toBase58()), findsNothing);
      expect(mainnet.watches.every((watch) => !watch.hasListener), isTrue);
      await tester.tap(find.text('Non-fungible'));
      await tester.pump();
      expect(mainnet.owners.last, second);
      mainnet.watches.first.add([nft]);
      mainnet.watches.last.add([]);
      await tester.pumpAndSettle();
      expect(find.text('No NFTs.'), findsOneWidget);
      // Both clusters deliberately use the same URL.
      final watches = mainnet.watches.length;
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(Cluster.devnet, Cluster.mainnet.defaultEndpoint);
      await tester.pumpAndSettle();
      expect(mainnet.watches, hasLength(watches));
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await tester.pumpAndSettle();
      expect(mainnet.watches.last.hasListener, isFalse);
      await tester.tap(find.text('Non-fungible'));
      await tester.pump();
      expect(mainnet.watches.length, greaterThan(watches));
      expect(mainnet.owners.last, second);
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
      for (final address in [ownership.owner, NftStandard.coreProgram]) {
        final path = container.read(routerProvider).state.uri.path;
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
