import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart'
    show AccountAddressAvatar, AccountListTile;
import 'package:soletheia/app.dart';
import 'package:soletheia/program.dart' show ProgramAvatar;
import 'package:soletheia/routing/router.dart';
import 'package:soletheia/view.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _Reader implements AccountReader, MintAccountReader {
  final accounts = <AccountAddress, Account>{};
  AccountAddress? failing;

  @override
  Future<TokenMetadataAccount?> readExternalMetadata(
    OtherDataAccount account,
  ) async => null;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    if (address == failing) return Stream.error(AccountReadFailed(Exception()));
    return Stream.value(accounts[address]);
  }

  @override
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  ) {
    return Stream.value({
      for (final mint in mints)
        if (accounts[mint.value] case DataAccountVariant(
          value: MintAccountVariant(:final value),
        ))
          mint: value,
    });
  }
}

void main() {
  AccountAddress key(int n) => AccountAddress(Uint8List(32)..last = n);
  final data = AccountData(Uint8List(3));
  final lamports = Lamports(BigInt.from(1000000000));
  final parent = MintAccountAddress(key(1));
  final wallet = WalletAccount(address: key(2));
  final system = key(3);
  final owner = key(4);
  final missing = key(5);
  final path = '/tokens/mint/${parent.value.toBase58()}';
  late _Reader reader;

  Future<ProviderContainer> start(
    WidgetTester tester, {
    double width = 400,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 950);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = TestWalletAccountRepository();
    await repo.save(const TestUnitOfWork(), wallet);
    final container = await walletAccountTestContainer(
      repository: repo,
      accountReader: (_) => reader,
      mintReader: reader,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    return container;
  }

  setUp(() {
    reader = _Reader();
    reader.accounts[system] = Account.system(
      SystemAccount(address: system, lamports: lamports, data: data),
    );
    reader.accounts[SystemAccount.programId] = Account.program(
      ProgramAccount.deployed(
        address: SystemAccount.programId,
        owner: owner,
        lamports: lamports,
        data: data,
      ),
    );
    reader.accounts[owner] = Account.data(
      DataAccount.other(
        OtherDataAccount(
          address: owner,
          owner: missing,
          lamports: lamports,
          data: data,
        ),
      ),
    );
  });

  void expectTypeAvatar(WidgetTester tester, String title, IconData icon) {
    final avatar = find.descendant(
      of: find.widgetWithText(AccountListTile, title),
      matching: find.widgetWithIcon(CircleAvatar, icon),
    );
    expect(tester.getSize(avatar), const Size.square(36));
  }

  Future<void> follow(
    WidgetTester tester,
    AccountAddress address,
    String title,
  ) async {
    final tile = find.byWidgetPredicate(
      (widget) => widget is AccountListTile && widget.address == address,
    );
    await tester.ensureVisible(tile);
    expect(
      find.descendant(of: tile, matching: find.text(title)),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: tile, matching: find.byType(ListTile)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('rounds only the outside corners of the multisig signer list', (
    tester,
  ) async {
    final container = await start(tester);
    final router = container.read(routerProvider);
    const corner = Radius.circular(16);
    for (final signers in [
      [system],
      [system, owner, missing],
    ]) {
      final multisig = key(10 + signers.length);
      reader.accounts[multisig] = Account.data(
        DataAccount.tokenMultisig(
          TokenMultisigAccount(
            address: multisig,
            lamports: lamports,
            data: data,
            program: TokenProgram.token2022,
            numRequiredSigners: 1,
            signers: signers,
          ),
        ),
      );
      router.go('/tokens/account/${multisig.toBase58()}');
      await tester.pumpAndSettle();
      for (final (index, signer) in signers.indexed) {
        final tile = find.widgetWithText(AccountListTile, signer.toBase58());
        final card = tester.widget<Card>(
          find.descendant(of: tile, matching: find.byType(Card)),
        );
        expect(
          card.shape,
          RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: index == 0 ? corner : Radius.zero,
              bottom: index == signers.length - 1 ? corner : Radius.zero,
            ),
          ),
        );
      }
    }
  });

  for (final width in [400.0, 1360.0]) {
    testWidgets(
      'opens a mint authority multisig and follows its signers at width $width',
      (tester) async {
        final multisig = key(9);
        reader.accounts[parent.value] = Account.data(
          DataAccount.mint(
            MintAccount(
              address: parent,
              lamports: lamports,
              data: data,
              program: TokenProgram.token2022,
              mintAuthority: multisig,
              supply: TokenAmount(BigInt.one),
              decimals: TokenDecimals(0),
            ),
          ),
        );
        reader.accounts[multisig] = Account.data(
          DataAccount.tokenMultisig(
            TokenMultisigAccount(
              address: multisig,
              lamports: lamports,
              data: data,
              program: TokenProgram.token2022,
              numRequiredSigners: 1,
              signers: [owner, system],
            ),
          ),
        );
        final container = await start(tester, width: width);
        final router = container.read(routerProvider);
        router.go('$path/account/${parent.value.toBase58()}');
        await tester.pumpAndSettle();
        const title = 'Token multisig account';
        final tile = find.widgetWithText(AccountListTile, title);
        expect(
          find.descendant(of: tile, matching: find.text('1 of 2')),
          findsNothing,
        );
        expect(
          find.descendant(of: tile, matching: find.text(multisig.toBase58())),
          findsOneWidget,
        );
        await follow(tester, multisig, title);
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
        expect(find.text('Required signatures'), findsOneWidget);
        expect(find.text('1 of 2'), findsOneWidget);
        expect(find.text('Signers'), findsOneWidget);
        for (final signer in [owner, system]) {
          final tile = find.widgetWithText(AccountListTile, signer.toBase58());
          final avatar = find.descendant(
            of: tile,
            matching: find.byType(CircleAvatar),
          );
          expect(tester.getSize(avatar), const Size.square(36));
        }
        await follow(tester, system, 'System account');
        expect(find.text('1 SOL'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Signers'), findsOneWidget);
      },
    );

    testWidgets(
      'follows system, program and data references and restores the previous page at width $width',
      (tester) async {
        final container = await start(tester, width: width);
        final router = container.read(routerProvider);
        final firstPath = '$path/account/${system.toBase58()}';
        router.go(firstPath);
        await tester.pumpAndSettle();
        expect(find.text('3 bytes'), findsOneWidget);
        expect(
          find.byType(TokenListView),
          width > 1000 ? findsOneWidget : findsNothing,
        );
        await follow(tester, SystemAccount.programId, 'Program account');
        expect(find.byType(ProgramDetailView), findsOneWidget);
        final appBar = find.widgetWithText(AppBar, 'Program account');
        expect(appBar, findsOneWidget);
        expect(
          find.descendant(of: appBar, matching: find.byType(ProgramAvatar)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(ProgramDetailView),
            matching: find.byType(SliverAppBar),
          ),
          findsNothing,
        );
        expectTypeAvatar(tester, 'Data account', Icons.storage_outlined);
        await follow(tester, owner, 'Data account');
        expect(find.text('Owner program'), findsOneWidget);
        const notFound = 'Account not found on this cluster.';
        expectTypeAvatar(tester, notFound, Icons.search_off);
        final avatar = find.widgetWithIcon(CircleAvatar, Icons.search_off);
        expect(
          tester.widget<CircleAvatar>(avatar).backgroundColor,
          Theme.of(tester.element(avatar)).colorScheme.surfaceContainerLowest,
        );
        await follow(tester, missing, notFound);
        expect(find.text(notFound), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Data size'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ProgramDetailView), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, firstPath);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(TokenHoldingDetailView), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(
        width == 400 ? TargetPlatform.iOS : TargetPlatform.macOS,
      ),
    );
  }

  testWidgets(
    'opens non-wallet token, mint and metadata accounts and retries failed lookups',
    (tester) async {
      final tokenAddress = key(6);
      final mintAddress = MintAccountAddress(key(7));
      final pda = key(8);
      final metadata = TokenMetadata(
        name: const TokenName('Other mint'),
        symbol: const TokenSymbol('OTHER'),
        source: TokenMetadataSource.metaplex(
          address: pda,
          owner: AccountAddress.fromBase58(
            TokenMetadataSource.metaplexProgramId,
          ),
        ),
        updateAuthority: system,
      );
      final token = TokenAccount(
        address: TokenAccountAddress(tokenAddress),
        lamports: lamports,
        data: data,
        owner: system,
        program: TokenProgram.original,
        mint: mintAddress,
        amount: TokenAmount(BigInt.from(1250)),
        isAssociated: true,
      );
      reader.accounts[tokenAddress] = Account.data(DataAccount.token(token));
      reader.accounts[mintAddress.value] = Account.data(
        DataAccount.mint(
          MintAccount(
            address: mintAddress,
            lamports: lamports,
            data: data,
            program: TokenProgram.original,
            mintAuthority: tokenAddress,
            supply: token.amount,
            decimals: TokenDecimals(2),
            metadata: metadata,
          ),
        ),
      );
      reader.accounts[pda] = Account.data(
        DataAccount.metadata(
          TokenMetadataAccount(
            mint: mintAddress,
            metadata: metadata,
            lamports: lamports,
            data: data,
          ),
        ),
      );
      reader.failing = tokenAddress;
      final container = await start(tester);
      final router = container.read(routerProvider);
      router.go('/tokens/account/${tokenAddress.toBase58()}');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      reader.failing = null;
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('12.5 OTHER'), findsOneWidget);
      expectTypeAvatar(tester, 'Mint account', Icons.token_outlined);
      await follow(tester, mintAddress.value, 'Mint account');
      expect(find.text('Supply'), findsOneWidget);
      expectTypeAvatar(
        tester,
        'Token account',
        Icons.account_balance_wallet_outlined,
      );
      expectTypeAvatar(
        tester,
        'Token metadata account',
        Icons.description_outlined,
      );
      await follow(tester, pda, 'Token metadata account');
      expect(find.text('Other mint'), findsOneWidget);
      final authorityTile = find.widgetWithText(
        AccountListTile,
        'System account',
      );
      final avatar = find.descendant(
        of: authorityTile,
        matching: find.byType(AccountAddressAvatar),
      );
      expect(tester.widget<AccountAddressAvatar>(avatar).address, system);
      await follow(tester, system, 'System account');
      expect(find.text('1 SOL'), findsOneWidget);

      router.go('/tokens/account/${pda.toBase58()}');
      await tester.pumpAndSettle();
      expect(find.byType(MetadataAccountDetailView), findsOneWidget);
      expect(find.text('Other mint'), findsOneWidget);
    },
  );
}
