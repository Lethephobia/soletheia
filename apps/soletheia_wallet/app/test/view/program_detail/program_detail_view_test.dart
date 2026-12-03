import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/program.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/token_holding_detail/mint_detail_tile.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _Holdings implements FungibleTokenHoldingReader {
  const _Holdings(this.mint);
  final MintAccount mint;

  @override
  Stream<List<FungibleTokenHolding>> watchByOwner(AccountAddress owner) {
    return Stream.value([
      FungibleTokenHolding(mintAccount: mint, accounts: const []),
    ]);
  }
}

class _Accounts implements AccountReader {
  _Accounts(this.program);
  final AccountAddress program;
  final updates = StreamController<Account?>.broadcast();
  final addresses = <AccountAddress>[];

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    addresses.add(address);
    return address == program ? updates.stream : Stream.value(null);
  }
}

class _Metadata implements ProgramMetadataReader {
  final updates =
      StreamController<Map<AccountAddress, ProgramMetadata>>.broadcast();
  final queries = <Set<AccountAddress>>[];

  @override
  Stream<Map<AccountAddress, ProgramMetadata>> watchMany(
    Set<AccountAddress> programs,
  ) {
    queries.add(programs);
    return updates.stream;
  }
}

void main() {
  final mint = MintAccount(
    lamports: Lamports(BigInt.zero),
    data: AccountData(Uint8List(0)),
    address: MintAccountAddress(AccountAddress(Uint8List(32)..last = 1)),
    program: TokenProgram.token2022,
    decimals: TokenDecimals(0),
    supply: TokenAmount(BigInt.one),
  );
  final id = mint.program.programId;
  final address = AccountAddress.fromBase58(id);
  final loader = AccountAddress(Uint8List(32)..last = 2);
  final data = AccountAddress(Uint8List(32)..last = 3);
  final upgradeAuthority = AccountAddress(Uint8List(32)..last = 4);
  final metadataAuthority = AccountAddress(Uint8List(32)..last = 5);
  final account = ProgramAccount(
    address: address,
    owner: loader,
    lamports: Lamports(BigInt.one),
    data: AccountData(Uint8List(0)),
    programData: ProgramData(
      programdataAddress: data,
      slot: 12345,
      upgradeAuthorityAddress: upgradeAuthority,
    ),
  );
  final metadata = ProgramMetadata(
    address: AccountAddress(Uint8List(32)..last = 6),
    authority: metadataAuthority,
    mutable: true,
    name: const ProgramName('Published program'),
    description: const ProgramDescription('Published description'),
    logo: ProgramLogoUri(Uri.https('example.com', 'logo.png')),
  );

  testWidgets(
    'the program tile and route share live metadata and load the executable only on the detail route',
    (tester) async {
      final accounts = _Accounts(address);
      final records = _Metadata();
      addTearDown(accounts.updates.close);
      addTearDown(records.updates.close);
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: address),
      );
      final container = await walletAccountTestContainer(
        repository: repository,
        holdingReader: (_) => _Holdings(mint),
        accountReader: (_) => accounts,
        programMetadataReader: (_) => records,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await tester.tap(find.byType(TokenBalanceTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(MintDetailTile));
      await tester.pumpAndSettle();
      final tile = find.byType(TokenProgramTile);
      await tester.ensureVisible(tile);
      expect(
        find.descendant(of: tile, matching: find.text('Token-2022')),
        findsOneWidget,
      );
      expect(accounts.addresses, isEmpty);
      expect(records.queries, [
        {address},
      ]);
      records.updates.add({address: metadata});
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: tile, matching: find.text('Published program')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<ProgramAvatar>(
              find.descendant(of: tile, matching: find.byType(ProgramAvatar)),
            )
            .logo,
        metadata.logo,
      );
      await tester.tap(tile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      accounts.updates.add(Account.program(account));
      await tester.pumpAndSettle();
      final page = find.byType(ProgramDetailView);
      expect(page, findsOneWidget);
      expect(records.queries, [
        {address},
      ]);
      expect(accounts.addresses.where((key) => key == address), [address]);
      expect(
        accounts.addresses,
        containsAll([loader, data, upgradeAuthority, metadataAuthority]),
      );
      for (final text in [
        'Published program',
        '12345',
        upgradeAuthority.toBase58(),
        metadataAuthority.toBase58(),
        'Published description',
      ]) {
        expect(
          find.descendant(of: page, matching: find.text(text)),
          findsOneWidget,
        );
      }
      records.updates.add({});
      accounts.updates.add(
        Account.program(
          account.copyWith(
            programData: account.programData!.copyWith(
              upgradeAuthorityAddress: null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: page, matching: find.text('Token-2022')),
        findsOneWidget,
      );
      expect(find.text('None (immutable)'), findsOneWidget);
      expect(find.text('No program metadata available.'), findsOneWidget);

      accounts.updates.addError(AccountReadFailed(Exception()));
      records.updates.add({address: metadata});
      await tester.pumpAndSettle();
      expect(find.text('Could not load the program account.'), findsOneWidget);
      expect(find.text('None (immutable)'), findsNothing);
      expect(find.text('Published description'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(accounts.addresses.where((key) => key == address), [
        address,
        address,
      ]);
      accounts.updates.add(
        Account.otherData(
          OtherDataAccount(
            address: address,
            owner: loader,
            lamports: account.lamports,
            data: account.data,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No'), findsOneWidget);
      expect(
        find.text('Program account not found on this cluster.'),
        findsNothing,
      );
      accounts.updates.add(null);
      await tester.pumpAndSettle();
      expect(
        find.text('Program account not found on this cluster.'),
        findsOneWidget,
      );
    },
  );

  test('replaces subscriptions when switching clusters or editing the active endpoint', () async {
    final main = _Metadata();
    final dev = _Metadata();
    final custom = _Metadata();
    for (final reader in [main, dev, custom]) {
      addTearDown(reader.updates.close);
    }
    final customEndpoint = RpcEndpoint(Uri.https('rpc.example.com'));
    final container = await walletAccountTestContainer(
      programMetadataReader: (endpoint) {
        if (endpoint == Cluster.mainnet.defaultEndpoint) return main;
        if (endpoint == Cluster.devnet.defaultEndpoint) return dev;
        if (endpoint == customEndpoint) return custom;
        throw StateError('Unexpected endpoint');
      },
    );
    final provider = programMetadataProvider(id);
    final subscription = container.listen(provider, (_, _) {});
    await container.read(currentRpcEndpointProvider.future);
    await container.pump();
    main.updates.add({address: metadata});
    expect((await container.read(provider.future))?.name, metadata.name);
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await container.pump();
    expect(subscription.read().asData, isNull);
    expect(main.updates.hasListener, isFalse);
    expect(dev.queries, [
      {address},
    ]);
    dev.updates.add({});
    expect(await container.read(provider.future), isNull);
    await container
        .read(networkRepositoryProvider)
        .saveEndpoint(Cluster.devnet, customEndpoint);
    await Future<void>.delayed(Duration.zero);
    await container.pump();
    expect(dev.updates.hasListener, isFalse);
    expect(custom.queries, [
      {address},
    ]);
    subscription.close();
    await container.pump();
    expect(custom.updates.hasListener, isFalse);
  });
}
