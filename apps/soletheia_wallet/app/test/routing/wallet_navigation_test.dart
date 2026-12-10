import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/shell.dart';
import 'package:soletheia/wallet_account.dart';

import '../support/pump_wallet_widget.dart';
import '../support/test_cluster_selection_store.dart';
import '../support/wallet_account_test_container.dart';

class _FailingClusterStore extends TestClusterSelectionStore {
  @override
  Future<void> write(Cluster cluster) async {
    throw Exception('Not saved');
  }
}

void main() {
  final first = AccountAddress(Uint8List(32));
  final second = AccountAddress(Uint8List(32)..last = 1);
  final detail = TransactionDetailRoute(signature: '1' * 64).location;

  Future<ProviderContainer> start(
    WidgetTester tester, {
    ClusterSelectionStore? clusterStore,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 840);
    addTearDown(tester.view.reset);
    final repository = TestWalletAccountRepository();
    for (final address in [first, second]) {
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: address),
      );
    }
    final container = await walletAccountTestContainer(
      repository: repository,
      clusterStore: clusterStore,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    return container;
  }

  for (final switchCluster in [false, true]) {
    final target = switchCluster ? 'cluster' : 'account';
    testWidgets('switching $target resets active and hidden branches', (
      tester,
    ) async {
      final container = await start(tester);
      final router = container.read(routerProvider);
      final shell = tester.element(find.byType(WalletAccountShell));
      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tap('Non-fungible');
      router.go(detail);
      await tester.pumpAndSettle();
      await tap('Trade');
      await tap('History');
      expect(router.state.uri.path, detail);
      await tap('Trade');
      expect(tester.element(find.byType(WalletAccountShell)), same(shell));
      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();
      if (switchCluster) {
        await tap('Switch cluster');
        await tap('Devnet');
        expect(shell.mounted, isTrue);
        await tap('Apply');
        expect(container.read(currentClusterProvider).value, Cluster.devnet);
      } else {
        await tap('Switch account');
        await tap(second.toBase58());
        expect(
          container.read(currentWalletAccountAddressProvider).value,
          second,
        );
      }
      expect(shell.mounted, isFalse);
      expect(router.state.uri.path, const TokenListRoute().location);
      expect(router.canPop(), isFalse);
      expect(
        find.byKey(const PageStorageKey('fungible-tokens')),
        findsOneWidget,
      );
      await tap('History');
      expect(router.state.uri.path, const TransactionHistoryRoute().location);
      expect(router.canPop(), isFalse);
      await tap('Trade');
      expect(router.state.uri.path, const TradeRoute().location);
    });
  }

  testWidgets('same selections and failed writes keep the open detail', (
    tester,
  ) async {
    final container = await start(tester, clusterStore: _FailingClusterStore());
    final router = container.read(routerProvider);
    router.go(detail);
    await tester.pumpAndSettle();
    final shell = tester.element(find.byType(WalletAccountShell));
    final account = container.read(
      currentWalletAccountAddressProvider.notifier,
    );
    final cluster = container.read(currentClusterProvider.notifier);
    await account.select(first);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, detail);
    await expectLater(
      account.select(AccountAddress(Uint8List(32)..last = 9)),
      throwsA(isA<WalletAccountNotFoundException>()),
    );
    await expectLater(cluster.select(Cluster.devnet), throwsException);
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(WalletAccountShell)), same(shell));
    expect(router.state.uri.path, detail);
    expect(container.read(currentClusterProvider).value, Cluster.mainnet);
    expect(container.read(currentWalletAccountAddressProvider).value, first);
  });
}
