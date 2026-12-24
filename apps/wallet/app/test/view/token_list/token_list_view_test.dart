import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:soletheia/account/account_list_tile.dart';
import 'package:soletheia/account/account_summary_card.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/button_group.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/token/sol_avatar.dart';
import 'package:soletheia/token/token_account_avatar.dart';
import 'package:soletheia/token/token_avatar.dart';
import 'package:soletheia/token/token_detail_field.dart';
import 'package:soletheia/token/token_detail_section.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/receive/receive_qr_code.dart';
import 'package:soletheia/view/token_holding_detail/mint_detail_tile.dart';
import 'package:soletheia/view/token_holding_detail/token_account_tile.dart';
import 'package:soletheia/view/token_holding_detail/token_holding_detail.dart';
import 'package:soletheia/view/token_list/sol_balance_card.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';
import 'package:soletheia/wallet_account.dart';
import 'package:soletheia/wallet_account/wallet_account_menu_group.dart';
import 'package:soletheia/wallet_account/wallet_account_menu_header.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
import '../../support/test_fungible_token_holding_reader.dart';
import '../../support/wallet_account_test_container.dart';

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

class _OffchainMetadata implements TokenOffchainMetadataReader {
  static const json = TokenMetadataJson(
    '{"external_url":"https://example.test/website",'
    '"extensions":{"tgann":"https://t.me/news","tggroup":"https://t.me/chat"},'
    '"attributes":[{"trait_type":"Network","value":"Solana"}],"custom":1.00}\n',
  );

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    return TokenOffchainMetadata(
      json: json,
      description: const TokenDescription('A project description.'),
      externalUrl: TokenExternalUri(Uri.https('example.test', '/website')),
      extensions: TokenOffchainMetadataExtensions(
        tgann: TokenExternalUri(Uri.https('t.me', '/news')),
        tggroup: TokenExternalUri(Uri.https('t.me', '/chat')),
      ),
      attributes: const [
        TokenMetadataAttribute(
          traitType: TokenTraitType('Network'),
          value: TokenTraitValue('Solana'),
        ),
      ],
    );
  }
}

class _Tokens extends TestFungibleTokenHoldingReader {
  _Tokens({
    this.extraAccounts = 0,
    this.associatedIndex = 0,
    this.mintCount = 1,
    this.mint,
    this.program = TokenProgram.original,
    this.metadata,
  });

  final int extraAccounts;
  final int? associatedIndex;
  final int mintCount;
  final MintAccountAddress? mint;
  final TokenProgram program;
  final TokenMetadata? metadata;

  @override
  Stream<List<FungibleTokenHolding>> holdingsFor(AccountAddress owner) {
    final mintAddress = mint ?? MintAccountAddress(owner);
    return Stream.value([
      for (var i = 0; i < mintCount; i++)
        FungibleTokenHolding(
          mintAccount: MintAccount(
            lamports: Lamports(BigInt.zero),
            data: AccountData(Uint8List(0)),
            address: MintAccountAddress(
              AccountAddress(Uint8List(32)..[31] = 5 + i),
            ),
            program: TokenProgram.token2022,
            decimals: TokenDecimals(0),
            supply: TokenAmount(BigInt.zero),
          ),
          accounts: const [],
        ),
      FungibleTokenHolding(
        mintAccount: MintAccount(
          lamports: Lamports(BigInt.zero),
          data: AccountData(Uint8List(0)),
          address: mintAddress,
          program: program,
          decimals: TokenDecimals(2),
          supply: TokenAmount(BigInt.parse('18446744073709551615')),
          mintAuthority: AccountAddress(Uint8List(32)..last = 42),
          metadata: metadata,
        ),
        accounts: [
          TokenAccount(
            lamports: Lamports(BigInt.zero),
            data: AccountData(Uint8List(0)),
            program: program,
            owner: owner,
            delegatedAmount: TokenAmount(BigInt.zero),
            isAssociated: associatedIndex == 0,
            address: TokenAccountAddress(
              AccountAddress(Uint8List(32)..last = 128),
            ),
            mint: mintAddress,
            amount: TokenAmount(BigInt.parse('9007199254740993')),
          ),
          for (var i = 1; i <= extraAccounts; i++)
            TokenAccount(
              lamports: Lamports(BigInt.zero),
              data: AccountData(Uint8List(0)),
              program: program,
              owner: owner,
              delegatedAmount: TokenAmount(BigInt.zero),
              isAssociated: associatedIndex == i,
              address: TokenAccountAddress(
                AccountAddress(Uint8List(32)..[31] = 128 + i),
              ),
              mint: mintAddress,
              amount: TokenAmount(BigInt.zero),
            ),
        ],
      ),
    ]);
  }
}

class _PagedAccounts implements TokenAccountReader, MintAccountReader {
  _PagedAccounts(this.holdings);

  final List<FungibleTokenHolding> holdings;
  final batches = <Set<MintAccountAddress>>[];

  @override
  Stream<List<TokenAccount>> watchByOwner(AccountAddress owner) {
    return Stream.value([
      for (final holding in holdings)
        holdings.last.accounts.single.copyWith(
          address: TokenAccountAddress(holding.mintAccount.address.value),
          mint: holding.mintAccount.address,
        ),
    ]);
  }

  @override
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  ) {
    batches.add(mints);
    return Stream.value({
      for (final holding in holdings)
        if (mints.contains(holding.mintAccount.address))
          holding.mintAccount.address: holding.mintAccount,
    });
  }
}

class _Nfts implements NftReader {
  final owners = <AccountAddress>[];

  @override
  Stream<List<Nft>> watchByOwner(AccountAddress owner) {
    owners.add(owner);
    return Stream.value([
      for (var index = 1; index <= 12; index++)
        Nft(
          ownership: NftOwnership(owner: owner),
          id: NftAssetId(AccountAddress(Uint8List(32)..last = index)),
          standard: const NftStandard.core(),
          name: TokenName('Collectible $index'),
        ),
    ]);
  }
}

void main() {
  testWidgets(
    'loads more mints on scroll and resolves a deep link outside the window',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1200, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final owner = AccountAddress(Uint8List(32));
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: owner),
      );
      final reader = _PagedAccounts(
        await _Tokens(mintCount: 45).holdingsFor(owner).first,
      );
      final container = await walletAccountTestContainer(
        repository: repository,
        holdingReader: (_) => DefaultFungibleTokenHoldingReader(reader, reader),
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await tester.pumpAndSettle();
      expect(reader.batches.single, hasLength(20));
      await tester.drag(
        find.byType(TokenBalanceTile).first,
        const Offset(0, -1300),
      );
      await tester.pumpAndSettle();
      expect(reader.batches.map((mints) => mints.length), [20, 20]);
      expect(reader.batches.first.intersection(reader.batches.last), isEmpty);
      final router = container.read(routerProvider);
      router.go(TokenHoldingDetailRoute(mint: owner.toBase58()).location);
      await tester.pumpAndSettle();
      expect(reader.batches.last, {MintAccountAddress(owner)});
      expect(find.byType(TokenHoldingDetail), findsOneWidget);
    },
  );

  testWidgets('token account actions respect ownership and frozen state', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final owner = AccountAddress(Uint8List(32));
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: owner),
    );
    final holdings = _Tokens(extraAccounts: 1);
    final tokens = await holdings.holdingsFor(owner).first;
    final chain = TestChainAccounts(tokens);
    final frozen = tokens.last.accounts.first.copyWith(frozen: true);
    final foreign = tokens.last.accounts.last.copyWith(
      owner: AccountAddress(Uint8List(32)..last = 80),
    );
    for (final token in [frozen, foreign]) {
      chain.accounts[token.address.value] = Account.data(
        DataAccount.token(token),
      );
    }
    final container = await walletAccountTestContainer(
      repository: repository,
      accountReader: (_) => chain,
      mintReader: chain.mintReader,
      holdingReader: (_) => holdings,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    final page = find.byType(TokenAccountDetailView);
    Finder action(String label) {
      return find.descendant(
        of: page,
        matching: find.widgetWithText(FilledButton, label),
      );
    }

    router.go('/tokens/account/${frozen.address.value.toBase58()}');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(action('Receive')).enabled, isTrue);
    for (final label in ['Send', 'Swap']) {
      expect(tester.widget<FilledButton>(action(label)).enabled, isFalse);
    }
    expect(tester.widget<FilledButton>(action('Close')).enabled, isFalse);
    final address = foreign.address.value.toBase58();
    router.go('/tokens/account/$address');
    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    expect(tester.widget<FilledButton>(action('Transactions')).enabled, isTrue);
    for (final label in ['Receive', 'Send', 'Swap', 'Tokens']) {
      expect(action(label), findsNothing);
    }
    router.go('/tokens/account/$address/receive?token-account=$address');
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsNothing);
    expect(
      find.text('Token account unavailable for this wallet.'),
      findsOneWidget,
    );
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets(
      'shows tokens for another account in read-only mode at ${width}dp',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final wallet = AccountAddress(Uint8List(32));
        final owner = AccountAddress(Uint8List(32)..first = 7);
        final repository = TestWalletAccountRepository();
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(address: wallet),
        );
        final mint = MintAccountAddress(
          AccountAddress(Uint8List(32)..first = 8),
        );
        final holdings = _Tokens(mintCount: 0, mint: mint);
        final nfts = _Nfts();
        final chain = TestChainAccounts(
          await holdings.holdingsFor(owner).first,
        );
        chain.accounts[owner] = Account.system(
          SystemAccount(
            address: owner,
            lamports: Lamports(BigInt.from(1000000007)),
            data: AccountData(Uint8List(0)),
          ),
        );
        final container = await walletAccountTestContainer(
          repository: repository,
          accountReader: (_) => chain,
          mintReader: chain.mintReader,
          holdingReader: (_) => holdings,
          solReader: (endpoint) =>
              _SolReader(endpoint, Cluster.testnet.defaultEndpoint),
          nftReader: (_) => nfts,
        );
        await pumpWalletWidget(
          tester,
          UncontrolledProviderScope(container: container, child: const App()),
        );
        final router = container.read(routerProvider);
        final address = owner.toBase58();
        final parent = '/tokens/account/$address';
        final holdingPath = '$parent/tokens/mint/${mint.value.toBase58()}';
        router.go(parent);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Tokens'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$parent/tokens');
        final card = tester.widget<AccountSummaryCard>(
          find.byType(AccountSummaryCard),
        );
        expect(card.address, owner);
        expect(card.lamports, Lamports(BigInt.from(1000000007)));
        expect(find.byType(SolBalanceCard), findsNothing);
        final tile = find.byType(TokenBalanceTile);
        expect(
          tester.widget<TokenBalanceTile>(tile).token.accounts.single.owner,
          owner,
        );
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, holdingPath);
        expect(find.byType(TokenHoldingDetail), findsOneWidget);
        for (final label in ['Send', 'Receive', 'Swap']) {
          expect(find.widgetWithText(FilledButton, label), findsNothing);
        }
        final linked = tester
            .widget<TokenAccountTile>(
              find.byType(TokenAccountTile),
            )
            .account
            .address
            .value;
        await tester.tap(find.byType(TokenAccountTile));
        await tester.pumpAndSettle();
        expect(
          router.state.uri.path,
          '$holdingPath/account/${linked.toBase58()}',
        );
        expect(find.byType(TokenAccountDetailView), findsOneWidget);
        final tokenUri = router.state.uri;
        expect(find.widgetWithText(FilledButton, 'Tokens'), findsNothing);
        final ownerTile = find.widgetWithText(AccountListTile, address);
        await tester.ensureVisible(ownerTile);
        await tester.tap(ownerTile);
        await tester.pumpAndSettle();
        final linkedUri = router.state.uri;
        await tester.tap(find.widgetWithText(FilledButton, 'Tokens'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$linkedUri/tokens');
        expect(
          tester
              .widget<AccountSummaryCard>(find.byType(AccountSummaryCard))
              .address,
          owner,
        );
        await tester.tap(find.byType(TokenBalanceTile));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TokenHoldingDetail>(find.byType(TokenHoldingDetail))
              .token
              .accounts
              .single
              .owner,
          owner,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(TokenHoldingDetailView),
            matching: find.byType(BackButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$linkedUri/tokens');
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri, linkedUri);
        await tester.tap(
          find.descendant(
            of: find.byType(AccountDetailView),
            matching: find.byType(BackButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri, tokenUri);
        await tester.tap(
          find.descendant(
            of: find.byType(TokenAccountDetailView),
            matching: find.byType(BackButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, holdingPath);
        if (width == 390) {
          await tester.pageBack();
          await tester.pumpAndSettle();
        } else {
          expect(tester.widget<TokenBalanceTile>(tile).selected, isTrue);
        }
        await tester.tap(find.text('Non-fungible'));
        await tester.pumpAndSettle();
        expect(nfts.owners, [owner]);
        await tester.tap(find.text('Collectible 1'));
        await tester.pumpAndSettle();
        expect(
          router.state.uri.path,
          startsWith('$parent/tokens/non-fungible/'),
        );
        final selectedNft = router.state.uri;
        for (final size in [839.0, 840.0, width]) {
          tester.view.physicalSize = Size(size, 844);
          await tester.pumpAndSettle();
          expect(router.state.uri, selectedNft);
          expect(find.widgetWithText(AppBar, 'Collectible 1'), findsOneWidget);
          expect(find.widgetWithText(FilledButton, 'Send'), findsNothing);
          expect(
            find.byType(AccountSummaryCard),
            size < 840 ? findsNothing : findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
        if (width == 390) {
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        await tester.tap(
          find.descendant(
            of: find.widgetWithText(AppBar, 'Tokens'),
            matching: find.byType(BackButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, parent);
        expect(
          container.read(currentWalletAccountAddressProvider).value,
          wallet,
        );
      },
    );

    testWidgets('opens and returns from a token account at ${width}dp', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final owner = AccountAddress(Uint8List(32));
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: owner),
      );
      final program = width == 390
          ? TokenProgram.original
          : TokenProgram.token2022;
      final holdings = _Tokens(extraAccounts: 1, program: program);
      final chain = TestChainAccounts(await holdings.holdingsFor(owner).first);
      final container = await walletAccountTestContainer(
        repository: repository,
        accountReader: (_) => chain,
        mintReader: chain.mintReader,
        holdingReader: (_) => holdings,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final mint = base58.encode(owner.bytes);
      final parent = TokenHoldingDetailRoute(mint: mint).location;
      router.go(parent);
      await tester.pumpAndSettle();
      final page = find.byType(TokenAccountDetailView);
      for (final (address, amount, title) in [
        (
          base58.encode(Uint8List(32)..last = 128),
          '90,071,992,547,409.93',
          'Associated token account',
        ),
        (base58.encode(Uint8List(32)..last = 129), '0', 'Token account'),
      ]) {
        final row = find.widgetWithText(TokenAccountTile, address);
        await tester.ensureVisible(row);
        final tile = tester.widget<ListTile>(
          find.descendant(of: row, matching: find.byType(ListTile)),
        );
        final avatar = find.descendant(
          of: row,
          matching: find.byType(TokenAccountAvatar),
        );
        expect(tester.getSize(avatar), const Size.square(36));
        expect(tester.widget<TokenAccountAvatar>(avatar).owner, owner);
        expect(
          find.descendant(of: avatar, matching: find.byType(TokenAvatar)),
          findsOneWidget,
        );
        expect((tile.title! as Text).data, title);
        expect(
          find.descendant(
            of: find.byWidget(tile.trailing!),
            matching: find.text(amount),
          ),
          findsOneWidget,
        );
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$parent/account/$address');
        expect(page, findsOneWidget);
        Finder action(String label) {
          return find.descendant(
            of: page,
            matching: find.widgetWithText(FilledButton, label),
          );
        }

        Future<void> tapAction(String label) async {
          if (action(label).evaluate().isEmpty) {
            await tester.tap(
              find.descendant(
                of: page,
                matching: find.byIcon(Icons.more_horiz),
              ),
            );
            await tester.pumpAndSettle();
            await tester.tap(
              find.widgetWithText(
                width < 600 ? ListTile : MenuItemButton,
                label,
              ),
            );
          } else {
            await tester.tap(action(label));
          }
          await tester.pumpAndSettle();
        }

        final group = tester.widget<StandardButtonGroup>(
          find.descendant(of: page, matching: find.byType(StandardButtonGroup)),
        );
        expect(group.actions.map((action) => action.label), [
          'Receive',
          'Send',
          'Swap',
          if (amount != '0') 'Burn',
          'Close',
          'Transactions',
        ]);
        await tapAction('Transactions');
        expect(router.state.uri.path, '$parent/account/$address/transactions');
        expect(find.widgetWithText(AppBar, 'Transactions'), findsOneWidget);
        expect(find.widgetWithText(AppBar, address), findsNothing);
        final card = find.widgetWithText(Card, address);
        expect(
          find.descendant(of: card, matching: find.byType(TokenAccountAvatar)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text(title)),
          findsOneWidget,
        );
        expect(find.text('No transactions.'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$parent/account/$address');
        await tapAction('Swap');
        expect(find.text('Preview: swap $mint'), findsOneWidget);
        final messenger = tester.binding.defaultBinaryMessenger;
        String? copied;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        });
        try {
          await tester.tap(find.byTooltip('Copy token account address'));
          await tester.pumpAndSettle();
          expect(copied, address);
          copied = null;
          await tapAction('Receive');
          expect(find.byType(ReceiveView), findsOneWidget);
          final label = find.text('Token account address');
          final qr = find.byType(QrImageView);
          final theme = Theme.of(tester.element(label));
          expect(
            tester.widget<Text>(label).style,
            theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          );
          expect(tester.getCenter(label).dx, tester.getCenter(qr).dx);
          expect(tester.getTopLeft(qr).dy - tester.getBottomLeft(label).dy, 12);
          expect(find.byType(TokenAvatar), findsOneWidget);
          expect(find.byType(SolAvatar), findsOneWidget);
          expect(
            tester.widget<QrImageView>(qr).semanticsLabel,
            'Token account QR code',
          );
          expect(
            tester.widget<SelectableText>(find.byType(SelectableText)).data,
            address,
          );
          await tester.tap(find.byTooltip('Copy token account address'));
          await tester.pumpAndSettle();
          expect(copied, address);
        } finally {
          messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$parent/account/$address');
        await tester.ensureVisible(
          find.descendant(of: page, matching: find.text('Mint')),
        );
        await tester.drag(
          find.descendant(of: page, matching: find.byType(CustomScrollView)),
          const Offset(0, -160),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(TokenListView),
          width == 1200 ? findsOneWidget : findsNothing,
        );
        expect(
          find.descendant(
            of: page,
            matching: find.widgetWithText(AppBar, title),
          ),
          findsOneWidget,
        );
        for (final value in ['Yes', 'Rent-exempt reserve', 'Token balance']) {
          expect(
            find.descendant(of: page, matching: find.text(value)),
            findsNothing,
          );
        }
        for (final value in [
          'Token account address',
          'Owner',
          'Mint',
          'Amount',
          'Is native',
          'No',
          'Delegate',
          'Delegated amount',
          'Close authority',
          'SOL balance',
          '0 SOL',
          '0 lamports',
        ]) {
          expect(
            find.descendant(of: page, matching: findDetailText(value)),
            findsOneWidget,
          );
        }
        for (final (label, value) in [
          ('Amount', amount),
          ('Delegated amount', '0'),
          ('Delegate', 'None'),
          ('Close authority', 'None'),
        ]) {
          expect(
            find.descendant(
              of: find.widgetWithText(TokenDetailField, label),
              matching: findDetailText(value),
            ),
            findsOneWidget,
          );
        }
        final programTile = find.widgetWithText(ListTile, program.programId);
        await tester.ensureVisible(programTile);
        await tester.pumpAndSettle();
        final divider = find.descendant(
          of: page,
          matching: find.byType(Divider),
        );
        expect(divider, findsOneWidget);
        expect(
          tester.getBottomLeft(programTile).dy,
          lessThan(tester.getCenter(divider).dy),
        );
        expect(
          tester.getCenter(divider).dy,
          lessThan(tester.getTopLeft(find.text('Delegate')).dy),
        );
        expect(
          tester.getBottomLeft(find.text('Delegate')).dy,
          lessThan(tester.getTopLeft(find.text('Delegated amount')).dy),
        );
        await tester.tap(programTile);
        await tester.pumpAndSettle();
        expect(
          router.state.uri.path,
          '$parent/account/$address,${program.programId}',
        );
        final programPage = find.byType(ProgramDetailView);
        expect(
          find.descendant(
            of: programPage,
            matching: find.text(program.programId),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.descendant(of: programPage, matching: find.byType(BackButton)),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$parent/account/$address');
        await tester.tap(
          find.descendant(of: page, matching: find.byType(BackButton)),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, parent);
        expect(find.byType(TokenHoldingDetailView), findsOneWidget);
      }
      router.go(
        '$parent/account/${base58.encode(Uint8List(32)..last = 99)}',
      );
      await tester.pumpAndSettle();
      expect(find.text('Account not found on this cluster.'), findsOneWidget);
      expect(find.byTooltip('Copy token account address'), findsNothing);
    });

    testWidgets('switching accounts clears the holding at ${width}dp', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final first = AccountAddress(Uint8List(32));
      final second = AccountAddress(Uint8List(32)..[0] = 1);
      final repository = TestWalletAccountRepository();
      for (final address in [first, second]) {
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(address: address),
        );
      }
      final container = await walletAccountTestContainer(
        repository: repository,
        holdingReader: (_) => _Tokens(),
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final detail = TokenHoldingDetailRoute(mint: base58.encode(first.bytes))
          .location;
      router.go(detail);
      await tester.pumpAndSettle();
      Future<void> switchTo(AccountAddress address) async {
        await tester.tap(find.byTooltip('Account menu').hitTestable().first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Switch account'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(ListTile, base58.encode(address.bytes)),
        );
        await tester.pumpAndSettle();
      }

      await switchTo(first);
      expect(router.state.uri.path, detail);
      await switchTo(second);
      expect(container.read(currentWalletAccountAddressProvider).value, second);
      expect(router.state.uri.path, const TokenListRoute().location);
      expect(find.byType(TokenListView), findsOneWidget);
      expect(find.byType(TokenHoldingDetailView), findsNothing);
      if (width == 1200) {
        expect(find.byType(DetailPanePlaceholder), findsOneWidget);
        router.go(
          TokenHoldingDetailRoute(mint: base58.encode(second.bytes)).location,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Trade'));
        await tester.pumpAndSettle();
        await switchTo(first);
        expect(router.state.uri.path, const TokenListRoute().location);
        expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      }
    });
  }

  for (final width in [390.0, 1200.0]) {
    testWidgets(
      'switches token categories and opens owned NFTs by asset ID at ${width}dp',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final repository = TestWalletAccountRepository();
        final owner = AccountAddress(Uint8List(32));
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(address: owner),
        );
        final nfts = _Nfts();
        final container = await walletAccountTestContainer(
          repository: repository,
          nftReader: (_) => nfts,
          holdingReader: (_) => _Tokens(),
        );
        await pumpWalletWidget(
          tester,
          UncontrolledProviderScope(container: container, child: const App()),
        );
        final router = container.read(routerProvider);
        if (width == 1200) {
          router.go(
            TokenHoldingDetailRoute(mint: base58.encode(owner.bytes)).location,
          );
          await tester.pumpAndSettle();
          expect(find.byType(TokenHoldingDetailView), findsOneWidget);
          expect(
            find.widgetWithText(TokenAccountTile, 'Associated token account'),
            findsOneWidget,
          );
        }
        final listView = tester.element(find.byType(TokenListView));
        final listPage = ModalRoute.of(listView);
        final tabs = DefaultTabController.of(listView);
        final initialUri = router.state.uri;
        expect(nfts.owners, isEmpty);
        await tester.tap(find.text('Non-fungible'));
        await tester.pumpAndSettle();
        expect(router.state.uri, initialUri);
        expect(tester.element(find.byType(TokenListView)), same(listView));
        expect(
          ModalRoute.of(tester.element(find.byType(SolBalanceCard))),
          same(listPage),
        );
        expect(
          DefaultTabController.of(tester.element(find.byType(TabBar))),
          same(tabs),
        );
        expect(tabs.index, 1);
        expect(find.byType(TokenBalanceTile), findsNothing);
        await tester.tap(find.byTooltip('Scan QR code'));
        await tester.pumpAndSettle();
        expect(find.byType(ScanView), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri, initialUri);
        expect(tabs.index, 1);
        await tester.tap(
          find.descendant(
            of: find.byType(SolBalanceCard),
            matching: find.widgetWithText(FilledButton, 'Receive'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ReceiveView), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri, initialUri);
        expect(tabs.index, 1);
        if (width == 1200) {
          expect(find.byType(TokenHoldingDetailView), findsOneWidget);
          await tester.tap(find.text('Fungible'));
          await tester.pumpAndSettle();
          final selected = tester
              .widgetList<TokenBalanceTile>(find.byType(TokenBalanceTile))
              .singleWhere((tile) => tile.selected);
          expect(selected.token.mintAccount.address.value, owner);
          await tester.tap(find.text('Non-fungible'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Collectible 2'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, 'Collectible 2'), findsOneWidget);
        expect(
          router.state.uri.pathSegments.last,
          AccountAddress(Uint8List(32)..last = 2).toBase58(),
        );
        expect(nfts.owners, [owner]);
        if (width == 390) {
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(find.text('Collectible 2'), findsOneWidget);
        }
        final uriBeforeSwitch = router.state.uri;
        await tester.tap(find.text('Fungible'));
        await tester.pumpAndSettle();
        expect(find.byType(TokenBalanceTile), findsWidgets);
        expect(router.state.uri, uriBeforeSwitch);
        expect(
          find.widgetWithText(AppBar, 'Collectible 2'),
          width == 1200 ? findsOneWidget : findsNothing,
        );
      },
    );
  }

  for (final width in [390.0, 1000.0]) {
    testWidgets(
      'pins the tabs and restores each scroll position at ${width}dp',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 420);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final repository = TestWalletAccountRepository();
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(address: AccountAddress(Uint8List(32))),
        );
        final nfts = _Nfts();
        final container = await walletAccountTestContainer(
          repository: repository,
          nftReader: (_) => nfts,
          holdingReader: (_) => _Tokens(mintCount: 24),
        );
        await pumpWalletWidget(
          tester,
          UncontrolledProviderScope(container: container, child: const App()),
        );

        final list = find.byKey(const PageStorageKey('fungible-tokens'));
        final nftList = find.byKey(const PageStorageKey('non-fungible-tokens'));
        ScrollPosition scrollPosition(Finder tabList) {
          final scrollable = find.descendant(
            of: tabList,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            ),
          );
          return tester.state<ScrollableState>(scrollable).position;
        }

        final firstRow = find
            .descendant(of: list, matching: find.byType(ListTile))
            .first;
        final viewport = tester.getRect(list);
        expect(
          find.descendant(of: list, matching: find.bySubtype<RawScrollbar>()),
          width == 390 ? findsOneWidget : findsNothing,
        );
        final row = tester.getRect(firstRow);
        expect(row.left, viewport.left + 16);
        expect(row.right, viewport.right - 16);
        expect(
          viewport.bottom,
          tester.getRect(find.byType(TokenListView)).bottom,
        );
        if (width == 390) {
          expect(viewport.right, width);
        } else {
          expect(
            viewport.right,
            tester.getRect(find.byType(DetailPanePlaceholder)).left,
          );
        }
        final surface = find
            .ancestor(of: firstRow, matching: find.byType(Material))
            .first;
        expect(
          tester.widget<Material>(surface).borderRadius,
          const BorderRadius.vertical(top: Radius.circular(16)),
        );
        expect(
          find.descendant(of: list, matching: find.byType(PinnedHeaderSliver)),
          findsOneWidget,
        );
        final rightBar = find.descendant(
          of: find.byType(TokenHoldingDetailView),
          matching: find.byType(AppBar),
        );
        if (width == 1000) {
          await tester.tap(
            find
                .descendant(
                  of: list,
                  matching: find.widgetWithText(ListTile, '0'),
                )
                .first,
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(rightBar).height, 112);
        }
        final position = scrollPosition(list);
        final firstTop = tester.getTopLeft(firstRow).dy;
        position.jumpTo(32);
        await tester.pump();
        expect(tester.getTopLeft(firstRow).dy, firstTop - 32);
        if (width == 1000) expect(tester.getSize(rightBar).height, 112);
        position.jumpTo(300);
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.byType(TabBar)).dy,
          tester.getTopLeft(list).dy,
        );
        await tester.tap(find.text('Non-fungible'));
        await tester.pumpAndSettle();
        final nftPosition = scrollPosition(nftList);
        expect(nftPosition.pixels, 0);
        const nftOffset = 48.0;
        expect(nftPosition.maxScrollExtent, greaterThanOrEqualTo(nftOffset));
        nftPosition.jumpTo(nftOffset);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fungible'));
        await tester.pumpAndSettle();
        expect(scrollPosition(list).pixels, 300);
        await tester.tap(find.text('Non-fungible'));
        await tester.pumpAndSettle();
        expect(scrollPosition(nftList).pixels, nftOffset);
        expect(nfts.owners, hasLength(1));

        await container
            .read(currentClusterProvider.notifier)
            .select(Cluster.devnet);
        await tester.pumpAndSettle();
        expect(find.byType(TokenHoldingDetailView), findsNothing);
        expect(scrollPosition(list).pixels, 0);
        await tester.tap(find.text('Non-fungible'));
        await tester.pumpAndSettle();
        expect(scrollPosition(nftList).pixels, 0);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets('shows the empty SPL message directly on the list background', (
    tester,
  ) async {
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final container = await walletAccountTestContainer(repository: repository);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final empty = find.text('No SPL tokens.');
    expect(tester.widget<Text>(empty).textAlign, TextAlign.center);
    final list = find.byKey(const PageStorageKey('fungible-tokens'));
    final listMaterials = find.descendant(
      of: list,
      matching: find.byType(Material),
    );
    expect(find.ancestor(of: empty, matching: listMaterials), findsNothing);
  });

  testWidgets('shows the account menu over an elevated SOL card', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final container = await walletAccountTestContainer(repository: repository);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();

    final menu = find.byType(WalletAccountMenuHeader);
    final card = find.byType(SolBalanceCard);
    expect(tester.getRect(menu).overlaps(tester.getRect(card)), isTrue);
    Material surfaceOf(Finder widget) {
      final surface = find
          .descendant(of: widget, matching: find.byType(Material))
          .first;
      return tester.widget<Material>(surface);
    }

    final theme = Theme.of(tester.element(menu));
    final colors = theme.colorScheme;
    final menuColor = theme.menuTheme.style?.backgroundColor?.resolve(const {});
    expect(menuColor, colors.surfaceContainerHighest);
    expect(surfaceOf(menu).color, menuColor);
    final groups = find.byType(WalletAccountMenuGroup);
    expect(groups, findsNWidgets(2));
    var bottom = tester.getBottomLeft(menu).dy;
    for (final group in [groups.first, groups.last]) {
      expect(surfaceOf(group).color, menuColor);
      expect(tester.getTopLeft(group).dy - bottom, 4);
      bottom = tester.getBottomLeft(group).dy;
    }
    final cardSurface = surfaceOf(card);
    expect(cardSurface.color, colors.surfaceContainerLow);
    expect(cardSurface.elevation, 1.0);
    final contrast =
        (surfaceOf(menu).color!.computeLuminance() + 0.05) /
        (cardSurface.color!.computeLuminance() + 0.05);
    expect(contrast, greaterThan(1.3));
  });

  testWidgets('reflows the exact SOL amount at 200% text size', (tester) async {
    final lamports = Lamports(BigInt.parse('1234567890123456789'));
    const label = '1,234,567,890.123456789 SOL';
    final heights = <double>[];
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) {
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Center(
                  child: SizedBox(
                    width: 240,
                    child: SingleChildScrollView(
                      child: SolBalanceCard(lamports: lamports),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final text = find.text(label);
      expect(text, findsOneWidget);
      final supporting = find.text('1,234,567,890,123,456,789 lamports');
      expect(supporting, findsOneWidget);
      expect(tester.getTopLeft(supporting).dx, tester.getTopLeft(text).dx);
      expect(
        tester.getTopLeft(supporting).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(text).dy),
      );
      final context = tester.element(text);
      final colors = Theme.of(context).colorScheme;
      final span = tester.widget<Text>(text).textSpan! as TextSpan;
      final unit = span.children!.whereType<TextSpan>().single;
      expect(unit.text, 'SOL');
      expect(unit.style?.color, colors.onSurfaceVariant);
      expect(DefaultTextStyle.of(context).style.color, colors.onSurface);
      expect(
        tester.widget<Text>(supporting).style?.color,
        colors.onSurfaceVariant,
      );
      expect(
        find.ancestor(of: text, matching: find.byType(FittedBox)),
        findsNothing,
      );
      heights.add(tester.getSize(text).height);
      expect(tester.takeException(), isNull);
    }
    expect(heights.last, greaterThan(heights.first));
  });

  testWidgets('previews Swap on the SOL card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SolBalanceCard(lamports: Lamports(BigInt.zero))),
      ),
    );
    expect(find.byIcon(Icons.more_vert), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Swap'));
    await tester.pumpAndSettle();
    expect(find.text('Preview: swap SOL'), findsOneWidget);
  });

  testWidgets('uses the selected foreground for the entire token row', (
    tester,
  ) async {
    final holdings = await _Tokens()
        .holdingsFor(AccountAddress(Uint8List(32)))
        .first;
    for (final selected in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: TokenBalanceTile(
              token: holdings.last,
              info: const TokenDisplayInfo(
                name: TokenName('USD Coin'),
                symbol: TokenSymbol('USDC'),
              ),
              selected: selected,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final title = tester.element(find.text('90,071,992,547,409.93 USDC'));
      expect(find.byTooltip('USD Coin'), findsNothing);
      final colors = Theme.of(title).colorScheme;
      final symbol =
          (tester.widget<Text>(find.text('90,071,992,547,409.93 USDC')).textSpan
                  as TextSpan)
              .children!
              .single;
      expect(
        symbol.style?.color,
        selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
      );
      expect(
        DefaultTextStyle.of(title).style.color,
        selected ? colors.onSecondaryContainer : colors.onSurface,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('USD Coin'))).style.color,
        selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
      );
    }
  });

  testWidgets(
    'keeps token amounts unselectable on long press and drag',
    (tester) async {
      final holdings = await _Tokens()
          .holdingsFor(AccountAddress(Uint8List(32)))
          .first;
      var opened = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: TokenBalanceTile(
                token: holdings.last,
                info: const TokenDisplayInfo(symbol: TokenSymbol('USDC')),
                selected: false,
                onTap: () => opened = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final mint = holdings.last.mintAccount.address.value.toBase58();
      expect(find.text(mint), findsOneWidget);
      expect(find.widgetWithText(Tooltip, mint), findsNothing);
      final amount = find.text('90,071,992,547,409.93 USDC');
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: amount, matching: find.byType(RichText)),
      );
      final bounds = tester.getRect(amount);
      final drag = await tester.startGesture(
        bounds.centerLeft + const Offset(1, 0),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveTo(bounds.center);
      await drag.moveTo(bounds.centerRight);
      await drag.up();
      await tester.pumpAndSettle();
      expect(paragraph.selections, isEmpty);
      expect(opened, isFalse);
      await tester.tap(amount);
      await tester.pumpAndSettle();
      expect(opened, isTrue);
      await tester.longPress(amount);
      await tester.pumpAndSettle();
      expect(paragraph.selections, isEmpty);
    },
  );

  for (final (associatedIndex, order) in [
    (2, [130, 128, 129]),
    (null, [128, 129, 130]),
  ]) {
    testWidgets(
      'receives into the first token account ${associatedIndex == null ? 'without' : 'with'} an ATA',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final repository = TestWalletAccountRepository();
        final owner = AccountAddress(Uint8List(32));
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(address: owner),
        );
        final holdings = _Tokens(
          associatedIndex: associatedIndex,
          extraAccounts: 2,
          metadata: TokenMetadata(
            source: TokenMetadataSource.metaplex(
              address: AccountAddress(Uint8List(32)..last = 8),
              owner: AccountAddress(
                base58.decode('metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s'),
              ),
            ),
            name: const TokenName('USD Coin'),
            symbol: const TokenSymbol('USDC'),
          ),
        );
        final tokens = await holdings.holdingsFor(owner).first;
        final chain = TestChainAccounts(tokens);
        final container = await walletAccountTestContainer(
          repository: repository,
          holdingReader: (_) => holdings,
          accountReader: (_) => chain,
          mintReader: chain.mintReader,
        );
        await pumpWalletWidget(
          tester,
          UncontrolledProviderScope(container: container, child: const App()),
        );
        final router = container.read(routerProvider);
        final path = TokenHoldingDetailRoute(mint: owner.toBase58()).location;
        final expected = [
          for (final last in order) base58.encode(Uint8List(32)..last = last),
        ];
        Finder action(String label) {
          return find.descendant(
            of: find.byType(TokenHoldingDetailView),
            matching: find.widgetWithText(FilledButton, label),
          );
        }

        router.go(path);
        for (final width in [390.0, 1200.0]) {
          tester.view.physicalSize = Size(width, 844);
          await tester.pumpAndSettle();
          expect(
            tester
                .widgetList<TokenAccountTile>(find.byType(TokenAccountTile))
                .map((tile) => tile.account.address.value.toBase58()),
            expected,
          );
          await tester.tap(action('Receive'));
          await tester.pumpAndSettle();
          expect(find.byType(ReceiveView), findsOneWidget);
          expect(router.state.uri.path, '$path/receive');
          expect(find.byType(TokenAvatar), findsOneWidget);
          expect(
            tester.widget<ReceiveQrCode>(find.byType(ReceiveQrCode)).address,
            expected.first,
          );
          expect(
            tester.widget<SelectableText>(find.byType(SelectableText)).data,
            expected.first,
          );
          await tester.pageBack();
          await tester.pumpAndSettle();
          if (action('Swap').evaluate().isEmpty) {
            await tester.tap(
              find.descendant(
                of: find.byType(TokenHoldingDetailView),
                matching: find.byIcon(Icons.more_horiz),
              ),
            );
            await tester.pumpAndSettle();
            await tester.tap(
              find.widgetWithText(
                width < 600 ? ListTile : MenuItemButton,
                'Swap',
              ),
            );
          } else {
            await tester.tap(action('Swap'));
          }
          await tester.pumpAndSettle();
          expect(find.text('Preview: swap USDC'), findsOneWidget);
          expect(router.state.uri.path, path);
        }
        final emptyMint = tokens.first.mintAccount.address.value.toBase58();
        router.go(TokenHoldingDetailRoute(mint: emptyMint).location);
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(action('Receive')).enabled, isFalse);
      },
    );
  }

  testWidgets(
    'resolves external metadata in account details with or without a referring mint',
    (tester) async {
      final owner = AccountAddress(Uint8List(32));
      final mint = base58.encode(owner.bytes);
      final program = TokenProgram.token2022;
      final target = AccountAddress(Uint8List(32)..last = 1);
      final metadataProgram = AccountAddress(Uint8List(32)..last = 2);
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: owner),
      );
      final holdings = _Tokens(
        mintCount: 0,
        program: program,
        metadata: TokenMetadata(
          name: const TokenName('Sample mint'),
          symbol: const TokenSymbol('SAM'),
          source: TokenMetadataSource.metadataPointer(
            address: target,
            owner: metadataProgram,
          ),
        ),
      );
      final chain = TestChainAccounts(await holdings.holdingsFor(owner).first);
      final container = await walletAccountTestContainer(
        repository: repository,
        accountReader: (_) => chain,
        mintReader: chain.mintReader,
        holdingReader: (_) => holdings,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      await tester.tap(find.byType(TokenBalanceTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Sample mint'));
      await tester.pumpAndSettle();
      final tile = find.widgetWithText(ListTile, target.toBase58());
      await tester.scrollUntilVisible(
        tile,
        160,
        scrollable: find.descendant(
          of: find.byType(MintDetailView),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Metadata pointer'), findsOneWidget);
      expect(find.text('Points to this mint'), findsNothing);
      expect(chain.metadataReads, isEmpty);
      final emitted = chain.emittedMetadata[target]!;
      final emittedMint = MintAccountAddress(
        AccountAddress(Uint8List(32)..last = 61),
      );
      chain.emittedMetadata[target] = emitted.copyWith(mint: emittedMint);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(
        router.state.uri.path,
        '/tokens/mint/$mint/account/$mint,${target.toBase58()}',
      );
      expect(
        find.byTooltip('Copy token metadata account address'),
        findsOneWidget,
      );
      expect(find.text('Token metadata account address'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Transactions'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(metadataProgram.toBase58()),
        160,
        scrollable: find.descendant(
          of: find.byType(MetadataAccountDetailView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text(metadataProgram.toBase58()), findsOneWidget);
      expect(find.text('Metadata URI'), findsNothing);
      expect(find.text('Metadata update authority'), findsOneWidget);
      expect(find.text('None'), findsOneWidget);
      expect(find.text('Mutability'), findsNothing);
      expect(find.text(emittedMint.value.toBase58()), findsOneWidget);
      router.go('/tokens');
      await tester.pumpAndSettle();
      router.go('/tokens/account/${target.toBase58()}');
      await tester.pumpAndSettle();
      expect(find.byType(MetadataAccountDetailView), findsOneWidget);
      expect(find.text(emittedMint.value.toBase58()), findsOneWidget);
      expect(chain.metadataReads, [target, target]);

      final other = AccountAddress(Uint8List(32)..last = 60);
      chain.accounts[other] = Account.data(
        DataAccount.other(
          OtherDataAccount(
            address: other,
            owner: metadataProgram,
            lamports: Lamports(BigInt.one),
            data: AccountData(Uint8List(0)),
          ),
        ),
      );
      router.go('/tokens/account/$mint,${other.toBase58()}');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Data account'), findsOneWidget);
    },
  );

  testWidgets('holding content uses the viewport width during a pane resize', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1974, 930);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final owner = AccountAddress(Uint8List(32));
    final holdings = await _Tokens().holdingsFor(owner).first;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            body: PaneBreakpoint.measure(
              child: ListDetailPanes(
                list: const SizedBox.shrink(),
                // The route can still have its previous width for a frame.
                navigator: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 1514,
                    child: CustomScrollView(
                      slivers: [
                        TokenHoldingDetail(
                          holdings.last,
                          readOnly: false,
                          info: const TokenDisplayInfo(
                            symbol: TokenSymbol('USDC'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    tester.view.physicalSize = const Size(2629, 930);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(CustomScrollView)).width, 1514);
    expect(tester.getSize(find.byType(MintDetailTile)).width, 720);
    expect(tester.getSize(find.byType(TokenAccountTile).first).width, 720);
  });

  testWidgets('rapid resizing keeps the holding details and scroll position', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(2054, 930);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final owner = AccountAddress(Uint8List(32));
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: owner),
    );
    final holdings = _Tokens(extraAccounts: 24);
    final container = await walletAccountTestContainer(
      repository: repository,
      holdingReader: (_) => holdings,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    final path = '/tokens/mint/${owner.toBase58()}';
    router.go(path);
    await tester.pumpAndSettle();
    final detail = find.byType(TokenHoldingDetailView);
    final scrollable = find.descendant(
      of: detail,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scrollable).position;
    for (final offset in [0.0, 480.0]) {
      position.jumpTo(offset);
      await tester.pump();
      for (final width in [2709.0, 2054.0, 2709.0, 1100.0, 2054.0]) {
        tester.view.physicalSize = Size(width, 930);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(router.state.uri.path, path);
        expect(position.pixels, offset);
        final viewport = tester.getRect(scrollable);
        final expectedWidth = (viewport.width - 32).clamp(0, 720);
        for (final tile in [
          if (offset == 0) find.byType(MintDetailTile),
          find.byType(TokenAccountTile).first,
        ]) {
          expect(tester.getSize(tile).width, expectedWidth);
          expect(tester.getRect(tile).left, viewport.left + 16);
        }
      }
    }
  });

  testWidgets('keeps the open mint when resizing between one and two panes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    const metaplex = 'metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s';
    final metadataAddress = AccountAddress(Uint8List(32)..last = 8);
    final owner = AccountAddress(Uint8List(32));
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: owner),
    );
    final holdings = _Tokens(
      extraAccounts: 24,
      metadata: TokenMetadata(
        source: TokenMetadataSource.metaplex(
          address: metadataAddress,
          owner: AccountAddress(base58.decode(metaplex)),
        ),
        uri: TokenMetadataUri.tryParse('https://example.test/metadata.json')!,
        updateAuthority: AccountAddress(Uint8List(32)..last = 68),
        isMutable: false,
        name: const TokenName('USD Coin'),
        symbol: const TokenSymbol('USDC'),
      ),
    );
    final chain = TestChainAccounts(await holdings.holdingsFor(owner).first);
    final container = await walletAccountTestContainer(
      repository: repository,
      offchainReader: _OffchainMetadata(),
      accountReader: (_) => chain,
      mintReader: chain.mintReader,
      holdingReader: (_) => holdings,
      solReader: (endpoint) {
        return _SolReader(endpoint, Cluster.devnet.defaultEndpoint);
      },
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    tester.view.physicalSize = const Size(840, 844);
    await tester.pumpAndSettle();
    final railWidth = tester.getSize(find.byType(NavigationRail)).width;
    tester.view.physicalSize = Size(railWidth + 839, 844);
    await tester.pumpAndSettle();
    expect(find.byType(TokenListView), findsOneWidget);
    expect(find.byType(TokenHoldingDetailView), findsNothing);
    tester.view.physicalSize = Size(railWidth + 840, 844);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens');
    expect(tester.getSize(find.byType(TabBar)).width, 360);
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, '0')).selected,
      isFalse,
    );
    expect(find.byType(TokenHoldingDetailView), findsNothing);
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.byType(DetailPanePlaceholder), findsNothing);
    expect(find.byType(TokenHoldingDetailView), findsNothing);
    await tester.tap(find.text('90,071,992,547,409.93 USDC'));
    await tester.pumpAndSettle();
    final detail = find.byType(TokenHoldingDetailView);
    Future<void> checkPinnedHeading() async {
      final appBar = find.descendant(of: detail, matching: find.byType(AppBar));
      final heading = find
          .ancestor(
            of: find.text('Token accounts'),
            matching: find.byType(ColoredBox),
          )
          .first;
      expect(
        tester.widget<ColoredBox>(heading).color,
        Theme.of(tester.element(detail)).colorScheme.surface,
      );
      final firstTile = find.byType(TokenAccountTile).first;
      expect(
        tester.getTopLeft(find.text('Token accounts')).dx,
        tester.getTopLeft(firstTile).dx,
      );
      expect(
        tester.getTopLeft(firstTile).dy -
            tester.getBottomLeft(find.text('Token accounts')).dy,
        4,
      );
      final scrollable = find.descendant(
        of: detail,
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(scrollable).position;
      final expanded = tester.getRect(appBar);
      expect(expanded.height, 112);
      final distance = tester.getRect(heading).top - expanded.top;
      for (final offset in [distance + 32, distance + 160]) {
        position.jumpTo(offset);
        await tester.pump();
        final collapsed = tester.getRect(appBar);
        expect(collapsed.height, 64);
        expect(collapsed.top, expanded.top);
        expect(tester.getRect(heading).top, collapsed.bottom);
      }
      position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(tester.getRect(appBar), expanded);
    }

    final card = find.ancestor(
      of: find.descendant(of: detail, matching: find.byType(CustomScrollView)),
      matching: find.descendant(of: detail, matching: find.byType(Card)),
    );
    final surface = Theme.of(tester.element(detail)).colorScheme.surface;
    final scaffold = find.descendant(
      of: detail,
      matching: find.byType(Scaffold),
    );
    expect(tester.widget<Scaffold>(scaffold).backgroundColor, surface);
    expect(
      tester
          .widget<AppBar>(
            find.descendant(of: detail, matching: find.byType(AppBar)),
          )
          .backgroundColor,
      surface,
    );
    expect(card, findsNothing);
    await checkPinnedHeading();
    expect(router.state.uri.path, '/tokens/mint/${'1' * 32}');
    expect(find.byType(TokenListView), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    const ataTitle = 'Associated token account';
    for (final (address, title, balance) in [
      (
        base58.encode(Uint8List(32)..last = 128),
        ataTitle,
        '90,071,992,547,409.93 USDC',
      ),
      (base58.encode(Uint8List(32)..last = 129), 'Token account', '0 USDC'),
    ]) {
      final row = tester.widget<ListTile>(
        find.descendant(
          of: find.widgetWithText(TokenAccountTile, address),
          matching: find.byType(ListTile),
        ),
      );
      expect((row.title! as Text).data, title);
      final addressText = find.byWidget(row.subtitle!);
      expect(tester.widget<Text>(addressText).data, address);
      expect(tester.widget<Text>(addressText).maxLines, 1);
      expect(tester.widget<Text>(addressText).overflow, TextOverflow.ellipsis);
      final amount = find.descendant(
        of: find.byWidget(row.trailing!),
        matching: find.text(balance),
      );
      expect(find.widgetWithText(Tooltip, address), findsNothing);
      final tooltip = find.ancestor(of: amount, matching: find.byType(Tooltip));
      expect(tester.widget<Tooltip>(tooltip).message, balance);
      expect(
        tester.getTopLeft(addressText).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byWidget(row.title!)).dy,
        ),
      );
      expect(
        tester.getTopLeft(amount).dx,
        greaterThan(tester.getTopRight(addressText).dx),
      );
    }
    final copied = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    Future<void> checkMintNavigation({required bool twoPanes}) async {
      expect(find.text('Metaplex PDA'), findsNothing);
      final tile = find.descendant(
        of: detail,
        matching: find.widgetWithText(ListTile, 'USD Coin'),
      );
      expect(tester.widget<ListTile>(tile).trailing, isNull);
      expect(tester.widget<ListTile>(tile).subtitle, isA<Text>());
      final address = tester.widget<ListTile>(tile).subtitle! as Text;
      expect(address.data, '1' * 32);
      expect(address.maxLines, 1);
      expect(address.overflow, TextOverflow.ellipsis);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(
        router.state.uri.path,
        '/tokens/mint/${'1' * 32}/account/${'1' * 32}',
      );
      expect(
        find.descendant(
          of: find.byType(MintDetailView),
          matching: find.text('USD Coin'),
        ),
        findsWidgets,
      );
      expect(find.text('Project metadata'), findsNothing);
      final description = find.text('A project description.');
      final website = find.text('example.test');
      expect(
        tester.getBottomLeft(description).dy,
        lessThan(tester.getTopLeft(website).dy),
      );
      for (final (label, url) in [
        ('example.test', 'https://example.test/website'),
        ('@news', 'https://t.me/news'),
        ('@chat', 'https://t.me/chat'),
      ]) {
        final link = find.widgetWithText(Tooltip, label);
        expect(tester.widget<Tooltip>(link).message, url);
        expect(find.text(url), findsNothing);
        expect(
          tester.getBottomLeft(link).dy,
          lessThan(tester.getTopLeft(find.text('Mint address')).dy),
        );
      }
      final mintAddressField = find
          .ancestor(
            of: find.text('Mint address'),
            matching: find.byType(Column),
          )
          .first;
      final fullAddress = find.descendant(
        of: mintAddressField,
        matching: find.text(address.data!),
      );
      expect(tester.widget<Text>(fullAddress).maxLines, isNull);
      final addressLabel = find.text('Mint address');
      final addressRect = tester.getRect(fullAddress);
      final addressSurface = find
          .ancestor(of: fullAddress, matching: find.byType(Material))
          .first;
      expect(
        tester.getRect(addressSurface).left,
        tester.getRect(addressLabel).left,
      );
      expect(addressRect.left - tester.getRect(addressSurface).left, 16);
      expect(
        find.descendant(
          of: addressSurface,
          matching: find.byTooltip('Copy mint address'),
        ),
        findsOneWidget,
      );
      final copyRect = tester.getRect(
        find.ancestor(
          of: find.byTooltip('Copy mint address'),
          matching: find.byType(IconButton),
        ),
      );
      expect(copyRect.left - addressRect.right, closeTo(4, 0.01));
      expect(copyRect.center.dy, closeTo(addressRect.center.dy, 0.01));
      expect(
        find.ancestor(of: fullAddress, matching: find.byType(SelectionArea)),
        findsOneWidget,
      );
      final programId = TokenProgram.original.programId;
      expect(find.text('Token program'), findsOneWidget);
      expect(find.text('Program account'), findsOneWidget);
      expect(findDetailText('2 decimals'), findsOneWidget);
      expect(find.text('Supply'), findsOneWidget);
      final supply = findDetailText('184,467,440,737,095,516.15 USDC');
      expect(supply, findsOneWidget);
      final supplyContext = tester.element(supply);
      final colors = Theme.of(supplyContext).colorScheme;
      final span = tester.widget<Text>(supply).textSpan! as TextSpan;
      final unit = span.children!.whereType<TextSpan>().single;
      expect(DefaultTextStyle.of(supplyContext).style.color, colors.onSurface);
      expect(unit.text?.trim(), 'USDC');
      expect(unit.style?.color, colors.onSurfaceVariant);
      expect(SelectionContainer.maybeOf(supplyContext), isNull);
      final number = find.descendant(
        of: supply,
        matching: find.text('184,467,440,737,095,516.15'),
      );
      expect(SelectionContainer.maybeOf(tester.element(number)), isNotNull);
      expect(SelectionContainer.maybeOf(tester.element(addressLabel)), isNull);
      expect(find.text('Mint authority'), findsOneWidget);
      expect(find.text('Freeze authority'), findsOneWidget);
      expect(find.text('None'), findsOneWidget);
      expect(find.byTooltip('Copy freeze authority address'), findsNothing);
      expect(find.byTooltip('Copy program ID'), findsNothing);
      copied.clear();
      final mintCopy = find.byTooltip('Copy mint address');
      await tester.ensureVisible(mintCopy);
      await tester.tap(mintCopy);
      await tester.pumpAndSettle();
      expect(copied, [address.data!]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final mintPath = '/tokens/mint/${'1' * 32}/account/${'1' * 32}';
      expect(router.state.uri.path, mintPath);
      final authorityAddress = base58.encode(Uint8List(32)..last = 42);
      final authorityTile = find.widgetWithText(ListTile, authorityAddress);
      await tester.ensureVisible(authorityTile);
      expect(
        find.descendant(of: authorityTile, matching: find.byType(IconButton)),
        findsNothing,
      );
      await tester.tap(authorityTile);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '$mintPath,$authorityAddress');
      expect(find.byType(AccountDetailView), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, mintPath);
      Future<void> checkProgram(String id, String parentPath) async {
        final programTile = find.widgetWithText(ListTile, id);
        final programTitle = find.descendant(
          of: programTile,
          matching: find.text('Program account'),
        );
        await tester.ensureVisible(programTitle);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: programTile, matching: find.byType(IconButton)),
          findsNothing,
        );
        final address = find.descendant(
          of: programTile,
          matching: find.text(id),
        );
        final subtitle = tester.widget<Text>(address);
        expect(subtitle.maxLines, 1);
        expect(subtitle.overflow, TextOverflow.ellipsis);
        await Scrollable.ensureVisible(
          tester.element(programTile),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer();
        await mouse.moveTo(tester.getCenter(address));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(find.text(id, findRichText: true), findsOneWidget);
        await mouse.removePointer();
        await tester.pumpAndSettle();
        await tester.tap(programTitle);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$parentPath,$id');
        final programDetail = find.byType(ProgramDetailView);
        expect(
          find.descendant(
            of: programDetail,
            matching: find.widgetWithText(AppBar, 'Program account'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: programDetail, matching: find.text(id)),
          findsOneWidget,
        );
        expect(
          find.byType(TokenListView),
          twoPanes ? findsOneWidget : findsNothing,
        );
        copied.clear();
        await tester.tap(find.byTooltip('Copy program ID'));
        await tester.pumpAndSettle();
        expect(copied, [id]);
        await tester.tap(
          find.descendant(of: programDetail, matching: find.byType(BackButton)),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, parentPath);
      }

      await checkProgram(programId, mintPath);
      expect(find.text('Metadata URI'), findsNothing);
      expect(find.widgetWithText(ListTile, metaplex), findsNothing);
      expect(
        find.byTooltip('Copy token metadata account address'),
        findsNothing,
      );
      final metadataTile = find.widgetWithText(
        ListTile,
        'Token metadata account',
      );
      expect(find.text('Metaplex PDA'), findsOneWidget);
      await tester.ensureVisible(metadataTile);
      await tester.pumpAndSettle();
      final metadataId = base58.encode(metadataAddress.bytes);
      expect(
        find.descendant(of: metadataTile, matching: find.text(metadataId)),
        findsOneWidget,
      );
      await tester.ensureVisible(metadataTile);
      await tester.tap(metadataTile);
      await tester.pumpAndSettle();
      final metadataPath = '$mintPath,$metadataId';
      expect(router.state.uri.path, metadataPath);
      final metadataView = find.byType(MetadataAccountDetailView);
      final metadataScaffold = tester.widget<Scaffold>(
        find.descendant(of: metadataView, matching: find.byType(Scaffold)),
      );
      final metadataBar = metadataScaffold.appBar! as AppBar;
      expect((metadataBar.title! as Text).data, 'Token metadata account');
      expect(find.text(_OffchainMetadata.json.format()), findsOneWidget);
      copied.clear();
      await tester.tap(find.byTooltip('Copy token metadata account address'));
      await tester.pumpAndSettle();
      expect(copied, [metadataId]);
      final copyJson = find.byTooltip('Copy metadata JSON');
      await Scrollable.ensureVisible(tester.element(copyJson), alignment: 0.5);
      await tester.pumpAndSettle();
      copied.clear();
      await tester.tap(copyJson);
      await tester.pumpAndSettle();
      expect(copied, [_OffchainMetadata.json.value]);
      // The copy confirmations cover the last tile on a compact screen.
      ScaffoldMessenger.of(tester.element(copyJson)).clearSnackBars();
      await tester.pumpAndSettle();
      expect(find.text('Immutable'), findsOneWidget);
      expect(
        find.text(AccountAddress(Uint8List(32)..last = 68).toBase58()),
        findsOneWidget,
      );
      expect(metadataBar.centerTitle, isFalse);
      expect(find.text('https://example.test/metadata.json'), findsOneWidget);
      expect(find.text('https://example.test/website'), findsOneWidget);
      expect(find.text('Network'), findsOneWidget);
      expect(find.text('Solana'), findsOneWidget);
      expect(
        find.byType(TokenListView),
        twoPanes ? findsOneWidget : findsNothing,
      );
      await tester.scrollUntilVisible(
        find.widgetWithText(ListTile, metaplex),
        180,
        scrollable: find
            .descendant(of: metadataView, matching: find.byType(Scrollable))
            .first,
      );
      expect(find.text('Owner program'), findsOneWidget);
      await checkProgram(metaplex, metadataPath);
      await tester.tap(
        find.descendant(of: metadataView, matching: find.byType(BackButton)),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, mintPath);
      final mintScrollable = find.descendant(
        of: find.byType(MintDetailView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Metaplex PDA'),
        180,
        scrollable: mintScrollable,
      );
      expect(find.text('Metaplex PDA'), findsOneWidget);
      tester.state<ScrollableState>(mintScrollable).position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.text('SOL balance'), findsOneWidget);
      expect(find.byType(MetadataAccountDetailView), findsNothing);
      expect(find.text('Token accounts'), findsNothing);
      final list = find.byType(TokenListView);
      expect(list, twoPanes ? findsOneWidget : findsNothing);
      if (twoPanes) {
        final row = find.descendant(
          of: list,
          matching: find.widgetWithText(ListTile, '90,071,992,547,409.93 USDC'),
        );
        expect(tester.widget<ListTile>(row).selected, isTrue);
      }
      final mintView = find.byType(MintDetailView);
      final mintBar = find.descendant(
        of: mintView,
        matching: find.byType(AppBar),
      );
      final avatar = find.descendant(
        of: mintBar,
        matching: find.byType(TokenAvatar),
      );
      expect(tester.getSize(mintBar).height, 136);
      final expandedTitle = find.byWidget(
        tester.widget<AppBar>(mintBar).flexibleSpace!,
      );
      final visibleTitle = find.descendant(
        of: expandedTitle,
        matching: find.text('USD Coin'),
      );
      final expandedAvatar = find.descendant(
        of: expandedTitle,
        matching: find.byType(TokenAvatar),
      );
      final subtitle = find.descendant(
        of: expandedTitle,
        matching: find.text('USDC'),
      );
      final subtitleText = tester.widget<Text>(subtitle);
      expect(subtitleText.maxLines, 1);
      expect(subtitleText.overflow, TextOverflow.ellipsis);
      expect(tester.getRect(subtitle).left, tester.getRect(visibleTitle).left);
      expect(
        tester.getRect(subtitle).top,
        greaterThanOrEqualTo(tester.getRect(visibleTitle).bottom),
      );
      expect(tester.getSize(expandedAvatar), const Size.square(36));
      expect(
        tester.getRect(expandedAvatar).right,
        lessThan(tester.getRect(visibleTitle).left),
      );
      if (!twoPanes) {
        tester.view.physicalSize = const Size(390, 240);
        await tester.pumpAndSettle();
        await tester.drag(
          find.descendant(of: mintView, matching: find.byType(Scrollable)),
          const Offset(0, -120),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(mintBar).height, 64);
        expect(avatar, findsNothing);
        expect(
          find.descendant(of: mintBar, matching: find.text('USDC')),
          findsNothing,
        );
        expect(
          find
              .descendant(of: mintBar, matching: find.text('USD Coin'))
              .hitTestable(),
          findsOneWidget,
        );
        await tester.drag(
          find.descendant(of: mintView, matching: find.byType(Scrollable)),
          const Offset(0, 200),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(mintBar).height, 136);
        expect(avatar, findsWidgets);
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpAndSettle();
      }
      await tester.tap(
        find.descendant(
          of: find.byType(MintDetailView),
          matching: find.byType(BackButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/tokens/mint/${'1' * 32}');
      expect(find.text('Token accounts'), findsOneWidget);
      expect(
        find.descendant(
          of: detail,
          matching: findDetailText('90,071,992,547,409.93 USDC'),
        ),
        findsWidgets,
      );
    }

    await checkMintNavigation(twoPanes: false);
    tester.view.physicalSize = const Size(1000, 844);
    await tester.pumpAndSettle();
    final shellSurface = find
        .descendant(
          of: find.widgetWithText(AppBar, 'Tokens'),
          matching: find.byType(Material),
        )
        .first;
    final detailScroll = tester.state<ScrollableState>(
      find
          .ancestor(
            of: find.text(ataTitle),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final initialSurface = tester.widget<Material>(shellSurface);
    expect(
      initialSurface.color,
      Theme.of(tester.element(detail)).colorScheme.surfaceContainer,
    );
    tester.view.physicalSize = const Size(1000, 400);
    await tester.pumpAndSettle();
    expect(detailScroll.position.maxScrollExtent, greaterThan(32));
    detailScroll.position.jumpTo(32);
    await tester.pumpAndSettle();
    final scrolledSurface = tester.widget<Material>(shellSurface);
    expect(scrolledSurface.color, initialSurface.color);
    expect(scrolledSurface.elevation, initialSurface.elevation);
    detailScroll.position.jumpTo(0);
    tester.view.physicalSize = const Size(1000, 844);
    await tester.pumpAndSettle();
    expect(tester.widget<Card>(card).color, surface);
    await checkMintNavigation(twoPanes: true);
    await checkPinnedHeading();
    expect(
      tester.getRect(card).bottom,
      tester.getRect(find.byType(TokenListView)).bottom - 16,
    );
    expect(
      find.descendant(of: card, matching: find.byType(CustomScrollView)),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(TabBar)).width, 360);
    expect(find.byType(TokenListView), findsOneWidget);
    expect(find.text(ataTitle), findsOneWidget);
    expect(
      tester
          .widget<ListTile>(
            find.descendant(
              of: find.byType(TokenListView),
              matching: find.widgetWithText(
                ListTile,
                '90,071,992,547,409.93 USDC',
              ),
            ),
          )
          .selected,
      isTrue,
    );
    await tester.tap(find.byTooltip('Expand navigation'));
    await tester.pumpAndSettle();
    expect(find.byType(TokenListView), findsNothing);
    expect(find.byType(TokenHoldingDetailView), findsOneWidget);
    expect(router.state.uri.path, '/tokens/mint/${'1' * 32}');
    await tester.tap(find.byTooltip('Collapse navigation'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TabBar)).width, 360);
    tester.view.physicalSize = Size(railWidth + 1200, 844);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TabBar)).width, 412);
    tester.view.physicalSize = const Size(1800, 844);
    await tester.pumpAndSettle();
    final viewport = tester.getRect(
      find.descendant(of: detail, matching: find.byType(CustomScrollView)),
    );
    expect(viewport.width, tester.getSize(card).width);
    expect(viewport.width, greaterThan(752));
    for (final tile in [
      find.byType(MintDetailTile),
      find.byType(TokenAccountTile).first,
    ]) {
      expect(tester.getSize(tile).width, 720);
      expect(tester.getRect(tile).left, viewport.left + 16);
    }
    await checkPinnedHeading();

    await tester.tap(find.byType(MintDetailTile));
    await tester.pumpAndSettle();
    final mintView = find.byType(MintDetailView);
    final appBar = tester.widget<AppBar>(
      find.descendant(of: mintView, matching: find.byType(AppBar)),
    );
    final titleAvatar = find.descendant(
      of: find.byWidget(appBar.flexibleSpace!),
      matching: find.byType(TokenAvatar),
    );
    final overview = find.descendant(
      of: mintView,
      matching: find.widgetWithText(TokenDetailSection, 'Mint address'),
    );
    expect(tester.getSize(overview).width, 720);
    expect(tester.getRect(overview).left, tester.getRect(titleAvatar).left);
    await tester.pageBack();
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(TokenListView), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('renders exact amounts for the selected owner and endpoint', (
    tester,
  ) async {
    final first = AccountAddress(Uint8List(32));
    final second = AccountAddress(Uint8List(32)..[0] = 1);
    final custom = RpcEndpoint(Uri.parse('https://custom.example/rpc'));
    final repository = TestWalletAccountRepository();
    for (final address in [first, second]) {
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: address),
      );
    }
    final container = await walletAccountTestContainer(
      repository: repository,
      holdingReader: (_) => _Tokens(),
      solReader: (endpoint) => _SolReader(endpoint, custom),
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(find.text('1 SOL'), findsOneWidget);
    expect(find.text('90,071,992,547,409.93'), findsOneWidget);
    await container
        .read(currentWalletAccountAddressProvider.notifier)
        .select(second);
    await tester.pumpAndSettle();
    expect(find.text('1.000000001 SOL'), findsOneWidget);
    expect(find.text('1,000,000,001 lamports'), findsOneWidget);
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await tester.pumpAndSettle();
    expect(find.text('2.000000001 SOL'), findsOneWidget);
    expect(find.text('2,000,000,001 lamports'), findsOneWidget);
    await container
        .read(networkRepositoryProvider)
        .saveEndpoint(Cluster.devnet, custom);
    await tester.pumpAndSettle();
    expect(find.text('3.000000001 SOL'), findsOneWidget);
    expect(find.text('3,000,000,001 lamports'), findsOneWidget);
  });
}
