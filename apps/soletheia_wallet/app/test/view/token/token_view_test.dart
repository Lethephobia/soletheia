import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

class _SolReader implements SolBalanceReader {
  _SolReader(this.endpoint, this.customEndpoint);

  final RpcEndpoint endpoint;
  final RpcEndpoint customEndpoint;

  @override
  Stream<Lamports> watch(AccountAddress owner) {
    final whole = endpoint == customEndpoint
        ? 3
        : endpoint == Cluster.devnet.defaultEndpoint
        ? 2
        : 1;
    return Stream.value(
      Lamports(BigInt.from(whole * 1000000000 + owner.bytes.first)),
    );
  }
}

class _Tokens implements TokenHoldingReader {
  @override
  Stream<List<TokenHolding>> watchByOwner(AccountAddress owner) {
    return Stream.value([
      TokenHolding(
        mintAccount: MintAccount(
          address: MintAccountAddress(owner),
          program: TokenProgram.original,
          decimals: TokenDecimals(2),
        ),
        accounts: [
          TokenAccount(
            owner: owner,
            isAssociated: false,
            address: TokenAccountAddress(owner),
            mint: MintAccountAddress(owner),
            amount: TokenAmount(BigInt.parse('9007199254740993')),
          ),
        ],
      ),
    ]);
  }
}

void main() {
  testWidgets('renders exact amounts for the selected owner and endpoint', (
    tester,
  ) async {
    final first = AccountAddress(Uint8List(32));
    final second = AccountAddress(Uint8List(32)..[0] = 1);
    final custom = RpcEndpoint(Uri.parse('https://custom.example/rpc'));
    final repository = TestAccountRepository();
    for (final address in [first, second]) {
      await repository.save(const TestUnitOfWork(), Account(address: address));
    }
    final container = await accountTestContainer(
      repository: repository,
      holdingReader: (_) => _Tokens(),
      solReader: (endpoint) => _SolReader(endpoint, custom),
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('90071992547409.93'), findsOneWidget);
    await container.read(currentAccountAddressProvider.notifier).select(second);
    await tester.pumpAndSettle();
    expect(find.text('1.000000001'), findsOneWidget);
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await tester.pumpAndSettle();
    expect(find.text('2.000000001'), findsOneWidget);
    await container
        .read(networkRepositoryProvider)
        .saveEndpoint(Cluster.devnet, custom);
    await tester.pumpAndSettle();
    expect(find.text('3.000000001'), findsOneWidget);
  });
}
