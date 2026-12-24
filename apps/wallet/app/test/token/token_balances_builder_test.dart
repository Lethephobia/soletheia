import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/wallet_account.dart';

import '../support/wallet_account_test_container.dart';

class _SolReader implements SolBalanceReader {
  @override
  Stream<Lamports> watch(AccountAddress owner) {
    final stream = StreamController<Lamports>.broadcast();
    streams.add(stream);
    return stream.stream;
  }

  final streams = <StreamController<Lamports>>[];

  Future<void> close() async {
    for (final stream in streams) {
      await stream.close();
    }
  }
}

void main() {
  testWidgets(
    'keeps balances through refresh errors only for the active selection',
    (tester) async {
      final sol = _SolReader();
      addTearDown(sol.close);
      final repository = TestWalletAccountRepository();
      final second = AccountAddress(Uint8List(32)..first = 2);
      for (final owner in [AccountAddress(Uint8List(32)), second]) {
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(address: owner),
        );
      }
      final container = await walletAccountTestContainer(
        repository: repository,
        solReader: (_) => sol,
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: TokenBalancesBuilder(
                builder: (state) {
                  return Text('balance ${state.lamports.value}');
                },
              ),
            ),
          ),
        ),
      );
      Future<void> pumpUpdates() async {
        await tester.pump();
        await tester.pump();
      }

      void expectLoading() {
        expect(find.textContaining('balance '), findsNothing);
        final progress = find.byType(CircularProgressIndicator);
        expect(progress, findsOneWidget);
        expect(
          tester.getCenter(progress),
          tester.getCenter(find.byType(Scaffold)),
        );
        expect(
          tester.widget<CircularProgressIndicator>(progress).semanticsLabel,
          'Loading balances',
        );
        expect(find.byType(LinearProgressIndicator), findsNothing);
      }

      for (var frame = 0; frame < 10 && sol.streams.isEmpty; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expectLoading();
      sol.streams.last.add(Lamports(BigInt.from(10)));
      await pumpUpdates();
      expect(find.text('balance 10'), findsOneWidget);
      sol.streams.last.addError(const SolBalanceReadFailed());
      await pumpUpdates();
      expect(find.text('balance 10'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      final refresh = find.byType(LinearProgressIndicator);
      expect(refresh, findsOneWidget);
      expect(
        tester.getTopLeft(refresh),
        tester.getTopLeft(find.byType(Scaffold)),
      );
      expect(
        tester.widget<LinearProgressIndicator>(refresh).semanticsLabel,
        'Refreshing balances',
      );
      sol.streams.last.add(Lamports(BigInt.from(11)));
      await pumpUpdates();
      expect(find.text('balance 11'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);

      await container
          .read(currentWalletAccountAddressProvider.notifier)
          .select(second);
      await pumpUpdates();
      expectLoading();
      sol.streams.last.add(Lamports(BigInt.from(20)));
      await pumpUpdates();
      expect(find.text('balance 20'), findsOneWidget);

      final network = container.read(networkRepositoryProvider);
      await network.saveEndpoint(
        Cluster.mainnet,
        Cluster.devnet.defaultEndpoint,
      );
      await pumpUpdates();
      expectLoading();
      sol.streams.last.add(Lamports(BigInt.from(30)));
      await pumpUpdates();
      expect(find.text('balance 30'), findsOneWidget);
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await pumpUpdates();
      expectLoading();
      sol.streams.last.addError(const SolBalanceReadFailed());
      await pumpUpdates();
      expectLoading();
      sol.streams.last.add(Lamports(BigInt.zero));
      await pumpUpdates();
      expect(find.text('balance 0'), findsOneWidget);
    },
  );
}
