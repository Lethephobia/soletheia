import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/token_list/nft_tile.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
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

void main() {
  final first = AccountAddress(Uint8List(32)..first = 1);
  final second = AccountAddress(Uint8List(32)..first = 2);
  final nft = Nft(id: NftAssetId(first), standard: const NftStandard.core());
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
