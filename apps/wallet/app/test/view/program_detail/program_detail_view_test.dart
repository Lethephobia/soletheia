import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        CircularProgressIndicator,
        CustomScrollView,
        LinearProgressIndicator,
        Material,
        MaterialApp,
        Scaffold,
        Scrollable,
        SingleChildScrollView,
        SliverAppBar,
        Theme;
import 'package:soletheia/account.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/clipboard.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/program.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/program_detail/program_metadata_section.dart';
import 'package:soletheia/view/token_holding_detail/mint_detail_tile.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
import '../../support/test_fungible_token_holding_reader.dart';
import '../../support/wallet_account_test_container.dart';
import '../../support/watch_test_accounts.dart';

class _Holdings extends TestFungibleTokenHoldingReader {
  const _Holdings(this.mint);
  final MintAccount mint;

  @override
  Stream<List<FungibleTokenHolding>> holdingsFor(AccountAddress owner) {
    return Stream.value([
      FungibleTokenHolding(mintAccount: mint, accounts: const []),
    ]);
  }
}

class _Accounts implements AccountReader {
  _Accounts(this.program, this.chain);
  final TestChainAccounts chain;
  final AccountAddress program;
  final updates = StreamController<Account?>.broadcast();
  final addresses = <AccountAddress>[];

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(Set<AccountAddress> keys) =>
      watchTestAccounts(keys, watchByAddress);

  @override
  Future<TokenMetadataAccount?> readExternalMetadata(
    OtherDataAccount account,
  ) async => null;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    addresses.add(address);
    return address == program ? updates.stream : chain.watchByAddress(address);
  }
}

class _SecurityTxt implements ProgramSecurityTxtReader {
  int reads = 0;

  @override
  Future<ProgramSecurityTxt?> read(DeployedProgramAccount program) async {
    reads++;
    return const ProgramSecurityTxt(
      name: ProgramName('Embedded program'),
      description: ProgramDescription('Embedded description'),
    );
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
  final account = DeployedProgramAccount(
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
    'the program tile and route share the program and its live metadata',
    (tester) async {
      final securityTxt = _SecurityTxt();
      final holdings = _Holdings(mint);
      final chain = TestChainAccounts(
        await holdings.holdingsFor(address).first,
      );
      final accounts = _Accounts(address, chain);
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
        holdingReader: (_) => holdings,
        mintReader: chain.mintReader,
        accountReader: (_) => accounts,
        programMetadataReader: (_) => records,
        programSecurityTxtReader: securityTxt,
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
      await tester.scrollUntilVisible(
        tile,
        160,
        scrollable: find.descendant(
          of: find.byType(MintDetailView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.descendant(of: tile, matching: find.text('Program account')),
        findsOneWidget,
      );
      expect(accounts.addresses.where((key) => key == address), [address]);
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
      expect(findDetailText('0.000000001 SOL'), findsOneWidget);
      expect(findDetailText('1 lamport'), findsOneWidget);
      final appBar = find.descendant(
        of: page,
        matching: find.byType(SliverAppBar),
      );
      final avatar = find.descendant(
        of: appBar,
        matching: find.byType(ProgramAvatar),
      );
      expect(appBar, findsOneWidget);
      final publishedTitle = find.descendant(
        of: appBar,
        matching: find.text('Published program'),
      );
      expect(publishedTitle, findsWidgets);
      expect(avatar, findsWidgets);
      expect(records.queries, [
        {address},
      ]);
      expect(accounts.addresses.where((key) => key == address), [address]);
      expect(
        accounts.addresses,
        containsAll([loader, data, upgradeAuthority, metadataAuthority]),
      );
      final scrollView = find.descendant(
        of: page,
        matching: find.byType(CustomScrollView),
      );
      await tester.drag(scrollView, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(avatar, findsNothing);
      expect(publishedTitle, findsWidgets);
      for (final text in [
        'Owner program',
        'ProgramData account',
        'Program metadata account',
        'Mutability',
        '12,345',
        upgradeAuthority.toBase58(),
        metadataAuthority.toBase58(),
        'Published description',
      ]) {
        expect(
          find.descendant(of: page, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(securityTxt.reads, 0);
      await tester.drag(scrollView, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(avatar, findsWidgets);
      records.updates.add({address: metadata.copyWith(description: null)});
      await tester.pumpAndSettle();
      expect(publishedTitle, findsWidgets);
      await tester.drag(scrollView, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(find.text('Embedded description'), findsOneWidget);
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
        find.descendant(of: appBar, matching: find.text('Embedded program')),
        findsWidgets,
      );
      expect(find.text('Executable'), findsNothing);
      final noUpgradeAuthority = find.descendant(
        of: find.widgetWithText(TokenDetailField, 'Upgrade authority'),
        matching: find.text('None'),
      );
      expect(noUpgradeAuthority, findsOneWidget);
      expect(find.text('Program metadata'), findsNothing);
      expect(find.text('Embedded description'), findsOneWidget);

      accounts.updates.addError(AccountReadFailed(Exception()));
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(noUpgradeAuthority, findsOneWidget);
      expect(page, findsOneWidget);
      expect(
        find.descendant(of: appBar, matching: find.text('Embedded program')),
        findsWidgets,
      );
      records.updates.add({address: metadata});
      await tester.pump();
      await tester.pump();
      expect(publishedTitle, findsWidgets);
      expect(noUpgradeAuthority, findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(accounts.addresses.where((key) => key == address), [
        address,
        address,
      ]);
      accounts.updates.add(
        Account.data(
          DataAccount.other(
            OtherDataAccount(
              address: address,
              owner: loader,
              lamports: account.lamports,
              data: account.data,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Data account'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(page, findsNothing);
      expect(find.text('Owner program'), findsOneWidget);
      accounts.updates.add(null);
      await tester.pumpAndSettle();
      expect(
        find.text('Account not found on this cluster.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'a builtin opens under its registration name and its loader is copy-only',
    (tester) async {
      final holdings = _Holdings(mint.copyWith(mintAuthority: address));
      final chain = TestChainAccounts(
        await holdings.holdingsFor(address).first,
      );
      const name = ProgramName('solana_system_program');
      chain.accounts[address] = Account.program(
        ProgramAccount.builtin(
          address: address,
          lamports: account.lamports,
          data: AccountData(Uint8List.fromList(name.value.codeUnits)),
          name: name,
        ),
      );
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: address),
      );
      final container = await walletAccountTestContainer(
        repository: repository,
        holdingReader: (_) => holdings,
        mintReader: chain.mintReader,
        accountReader: (_) => chain,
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
      await tester.scrollUntilVisible(
        tile,
        160,
        scrollable: find.descendant(
          of: find.byType(MintDetailView),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TokenProgramTile, name.value), findsOneWidget);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SliverAppBar, name.value), findsWidgets);
      expect(findDetailText('0.000000001 SOL'), findsOneWidget);
      expect(findDetailText('1 lamport'), findsOneWidget);
      final owner = find.widgetWithText(TokenDetailField, 'Owner program ID');
      expect(
        find.descendant(of: owner, matching: find.text('Native Loader')),
        findsNothing,
      );
      expect(
        find.descendant(of: owner, matching: find.byType(AccountListTile)),
        findsNothing,
      );
      final copy = find.descendant(
        of: owner,
        matching: find.byType(CopyableValue),
      );
      final background = find
          .descendant(of: copy, matching: find.byType(Material))
          .first;
      expect(
        tester.widget<Material>(background).color,
        Theme.of(tester.element(owner)).colorScheme.surfaceContainerLowest,
      );
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final button = find.descendant(
        of: owner,
        matching: find.byTooltip('Copy owner program ID'),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(copied, ProgramAccount.nativeLoaderId.toBase58());
    },
  );

  testWidgets('metadata stays hidden on first load and appears after retry', (
    tester,
  ) async {
    final records = _Metadata();
    addTearDown(records.updates.close);
    final container = await walletAccountTestContainer(
      programMetadataReader: (_) => records,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProgramMetadataSection(programId: id),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(records.queries, [
      {address},
    ]);
    expect(tester.getSize(find.byType(ProgramMetadataSection)).height, 0);

    records.updates.addError(ProgramMetadataReadFailed(Exception()));
    await tester.pump();
    await tester.pump();
    expect(find.text('Program metadata'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    final indicator = find.byType(CircularProgressIndicator);
    expect(indicator, findsOneWidget);
    expect(
      tester.getCenter(indicator).dx,
      tester.getCenter(find.byType(ProgramMetadataSection)).dx,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(records.queries, [
      {address},
      {address},
    ]);
    records.updates.add({address: metadata});
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
    expect(find.text('Program metadata'), findsOneWidget);
    expect(find.text('Published description'), findsOneWidget);
    records.updates.add({});
    await tester.pumpAndSettle();
    expect(find.text('Program metadata'), findsNothing);
    expect(tester.getSize(find.byType(ProgramMetadataSection)).height, 0);
  });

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
    await Future<void>.microtask(() {});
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
    await Future<void>.microtask(() {});
    expect(dev.updates.hasListener, isFalse);
    expect(custom.queries, [
      {address},
    ]);
    subscription.close();
    await container.pump();
    expect(custom.updates.hasListener, isFalse);
  });
}
