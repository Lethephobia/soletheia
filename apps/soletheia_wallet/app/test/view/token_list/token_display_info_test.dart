import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show AppBar, ListTile;
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/token.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

class _Holdings implements TokenHoldingReader {
  final changes = StreamController<int>.broadcast();

  @override
  Stream<List<TokenHolding>> watchByOwner(AccountAddress owner) async* {
    final mint = MintAccountAddress(owner);
    List<TokenHolding> holdings(int amount) {
      return [
        TokenHolding(
          mintAccount: MintAccount(
            address: mint,
            program: TokenProgram.original,
            decimals: TokenDecimals(0),
            supply: TokenAmount(BigInt.from(amount)),
          ),
          accounts: [
            TokenAccount(
              address: TokenAccountAddress(owner),
              owner: owner,
              mint: mint,
              amount: TokenAmount(BigInt.from(amount)),
              isAssociated: true,
            ),
          ],
        ),
      ];
    }

    yield holdings(100);
    yield* changes.stream.map(holdings);
  }
}

class _Registry implements TokenRegistry {
  final requests = <Cluster>[];
  final response = Completer<TokenRegistryEntry>();
  @override
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  ) async {
    requests.add(cluster);
    if (cluster == Cluster.devnet) return {};
    return {mints.single: await response.future};
  }
}

void main() {
  testWidgets('shares display info across panes, balance and supply updates', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1100, 820);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final holdings = _Holdings();
    addTearDown(holdings.changes.close);
    final registry = _Registry();
    final repository = TestAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      Account(address: AccountAddress(Uint8List(32))),
    );
    final container = await accountTestContainer(
      repository: repository,
      holdingReader: (_) => holdings,
      tokenRegistry: registry,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    await tester.tap(find.text('100'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailPanePlaceholder), findsNothing);
    expect(registry.requests, [Cluster.mainnet]);
    holdings.changes.add(125);
    await tester.pumpAndSettle();
    expect(find.text('125'), findsWidgets);

    final logo = TokenImageUri(Uri.https('example.test', '/logo.png'));
    registry.response.complete(
      TokenRegistryEntry(
        name: const TokenName('Registry token'),
        symbol: const TokenSymbol('REG'),
        logoUri: logo,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Registry token'), findsNWidgets(2));
    expect(find.widgetWithText(ListTile, '125 REG'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('125 REG')),
      findsWidgets,
    );
    expect(
      tester
          .widgetList<TokenAvatar>(find.byType(TokenAvatar))
          .map((avatar) => avatar.info.logoUri),
      [logo, logo],
    );

    holdings.changes.addError(const MintAccountReadFailed(FormatException()));
    await tester.pumpAndSettle();
    expect(find.text('Registry token'), findsNWidgets(2));
    expect(find.widgetWithText(ListTile, '125 REG'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('125 REG')),
      findsWidgets,
    );
    expect(find.text('Retry'), findsOneWidget);
    holdings.changes.add(150);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, '150 REG'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('150 REG')),
      findsWidgets,
    );
    expect(find.text('Retry'), findsNothing);
    expect(registry.requests, [Cluster.mainnet]);
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await tester.pumpAndSettle();
    expect(registry.requests, [Cluster.mainnet, Cluster.devnet]);
    expect(find.text('Registry token'), findsNothing);
  });
}
