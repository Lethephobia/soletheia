import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart'
    show AccountAddressAvatar, AccountListTile;
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/nft.dart' show NftAccountArtwork;
import 'package:soletheia/program.dart' show ProgramAvatar;
import 'package:soletheia/routing/router.dart';
import 'package:soletheia/token.dart'
    show TokenAccountAvatar, TokenAmountLabel, TokenAvatar;
import 'package:soletheia/view.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

import '../../support/test_mint_account_reader.dart';
import '../../support/watch_test_accounts.dart';

class _Metadata implements TokenOffchainMetadataReader {
  final requests = <TokenMetadataUri>[];
  final image = TokenImageUri(Uri.https('example.test', '/fern.png'));

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    requests.add(uri);
    return TokenOffchainMetadata(
      json: const TokenMetadataJson('{"name":"Fern"}'),
      name: const TokenName('Fern'),
      symbol: const TokenSymbol('LEAF'),
      description: const TokenDescription('A woodland study.'),
      attributes: const [
        TokenMetadataAttribute(
          traitType: TokenTraitType('Season'),
          value: TokenTraitValue('Spring'),
        ),
      ],
      image: image,
    );
  }
}

class _Reader implements AccountReader {
  final accounts = <AccountAddress, Account>{};
  final updates = <AccountAddress, Stream<Account?>>{};
  AccountAddress? failing;
  Future<TokenMetadataAccount?>? externalMetadata;
  Stream<Map<MintAccountAddress, MintAccount>>? mintUpdates;

  @override
  Future<TokenMetadataAccount?> readExternalMetadata(
    OtherDataAccount account,
  ) async => externalMetadata;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    if (address == failing) return Stream.error(AccountReadFailed(Exception()));
    return updates[address] ?? Stream.value(accounts[address]);
  }

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) => watchTestAccounts(addresses, watchByAddress);

  late final mintReader = TestMintAccountReader(_watchMints);

  Stream<Map<MintAccountAddress, MintAccount>> _watchMints(
    Set<MintAccountAddress> mints,
  ) {
    return mintUpdates ??
        Stream.value({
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
    double height = 950,
    TokenOffchainMetadataReader? metadata,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = TestWalletAccountRepository();
    await repo.save(const TestUnitOfWork(), wallet);
    final container = await walletAccountTestContainer(
      repository: repo,
      accountReader: (_) => reader,
      mintReader: reader.mintReader,
      offchainReader: metadata,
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

  for (final width in [400.0, 1360.0]) {
    testWidgets('opens a Core asset from a generic account at width $width', (
      tester,
    ) async {
      final metadata = _Metadata();
      final uri = TokenMetadataUri.tryParse('https://example.test/core.json')!;
      final asset = MplCoreAssetAccount(
        address: NftAssetId(missing),
        owner: system,
        lamports: lamports,
        data: data,
        name: const TokenName('Fern #9'),
        uri: uri,
        updateAuthority: MplCoreUpdateAuthority.collection(owner),
        seq: MplCoreAssetSequence(BigInt.from(1234)),
      );
      reader.accounts[missing] = Account.data(DataAccount.mplCoreAsset(asset));
      final container = await start(
        tester,
        width: width,
        height: 1400,
        metadata: metadata,
      );
      final router = container.read(routerProvider);
      router.go('/tokens/account/${owner.toBase58()}');
      await tester.pumpAndSettle();
      final tile = find.widgetWithText(AccountListTile, 'Fern #9');
      final thumb = find.descendant(
        of: tile,
        matching: find.byType(NftAccountArtwork),
      );
      expect(tester.getSize(thumb), const Size.square(36));
      expect(tester.widget<NftAccountArtwork>(thumb).image, metadata.image);
      expect(metadata.requests, [uri]);
      await follow(tester, missing, 'Fern #9');
      expect(find.byType(MplCoreAssetDetailView), findsOneWidget);
      expect(find.text('Fern #9'), findsOneWidget);
      expect(find.text('LEAF'), findsOneWidget);
      expect(find.text('Metaplex Core'), findsOneWidget);
      expect(find.text('Transactions'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Tokens'), findsNothing);
      expect(find.text('A woodland study.'), findsOneWidget);
      expect(findDetailText('1 SOL'), findsOneWidget);
      final artwork = tester.getRect(find.byType(NftAccountArtwork));
      final action = tester.getRect(find.text('Transactions'));
      final trait = tester.getRect(find.text('Season'));
      if (width == 400) {
        expect(action.top, greaterThan(artwork.bottom));
      } else {
        expect(action.left, greaterThan(artwork.right));
        expect(trait.left, greaterThan(artwork.right));
      }
      final fields = [
        'A woodland study.',
        'Standard',
        'Asset ID',
        'SOL balance',
        'Season',
        'Owner',
        'Update authority (collection)',
        'Sequence number',
        'Data size',
        'Owner program',
        'Metadata URI',
      ];
      final offsets = fields.map(
        (label) => tester.getTopLeft(find.text(label)).dy,
      );
      expect(offsets, orderedEquals(offsets.toList()..sort()));
      expect(find.text('Update authority (collection)'), findsOneWidget);
      expect(findDetailText('1,234'), findsOneWidget);
      expect(find.text('Metadata URI'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MplCoreAssetDetailView),
          matching: find.text('Send'),
        ),
        findsNothing,
      );
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(NftAccountArtwork),
                matching: find.byType(AspectRatio),
              ),
            )
            .width,
        lessThanOrEqualTo(400),
      );
      await follow(tester, system, 'System account');
      expect(find.text('System account'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('keeps an unnamed immutable Core asset usable without metadata', (
    tester,
  ) async {
    reader.accounts[missing] = Account.data(
      DataAccount.mplCoreAsset(
        MplCoreAssetAccount(
          address: NftAssetId(missing),
          owner: system,
          lamports: lamports,
          data: data,
          name: const TokenName(''),
          updateAuthority: const MplCoreUpdateAuthority.none(),
        ),
      ),
    );
    final container = await start(tester);
    container.read(routerProvider).go('/tokens/account/${missing.toBase58()}');
    await tester.pumpAndSettle();
    expect(find.text('Metaplex Core asset'), findsOneWidget);
    expect(find.text('None'), findsOneWidget);
    expect(find.text('Sequence number'), findsNothing);
    expect(find.text('Metadata URI'), findsNothing);
    expect(find.byType(NftAccountArtwork), findsNothing);
    expect(find.text('System account'), findsOneWidget);
  });

  for (final program in TokenProgram.values) {
    testWidgets(
      'shows NFT artwork on token and mint accounts for ${program.name}',
      (tester) async {
        final metadata = _Metadata();
        final uri = TokenMetadataUri.tryParse(
          'https://example.test/mint.json',
        )!;
        final metaplex = program == TokenProgram.original;
        final mint = MintAccount(
          address: parent,
          lamports: lamports,
          data: data,
          program: program,
          supply: TokenAmount(BigInt.one),
          decimals: TokenDecimals(0),
          isMetaplexNft: metaplex,
          metadata: metaplex
              ? TokenMetadata(
                  name: const TokenName(''),
                  symbol: const TokenSymbol('ART'),
                  uri: uri,
                  source: TokenMetadataSource.metaplex(
                    address: key(12),
                    owner: AccountAddress.fromBase58(
                      TokenMetadataSource.metaplexProgramId,
                    ),
                  ),
                )
              : null,
          extensions: [
            if (!metaplex)
              MintExtension.known(
                MintExtensionType.tokenMetadata,
                value: MintExtensionValue.tokenMetadata(
                  const TokenName(''),
                  const TokenSymbol('ART'),
                  uri,
                ),
              ),
          ],
        );
        reader.accounts[parent.value] = Account.data(DataAccount.mint(mint));
        reader.accounts[missing] = Account.data(
          DataAccount.token(
            TokenAccount(
              address: TokenAccountAddress(missing),
              lamports: lamports,
              data: data,
              program: program,
              mint: parent,
              owner: system,
              amount: TokenAmount(BigInt.one),
              delegatedAmount: TokenAmount(BigInt.zero),
              isAssociated: false,
            ),
          ),
        );
        final container = await start(tester, height: 1400, metadata: metadata);
        final router = container.read(routerProvider);
        router.go('/tokens/account/${owner.toBase58()}');
        await tester.pumpAndSettle();
        final avatar = find.byType(TokenAccountAvatar);
        expect(tester.widget<TokenAccountAvatar>(avatar).owner, system);
        expect(tester.widget<TokenAccountAvatar>(avatar).isNonFungible, isTrue);
        expect(
          find.descendant(
            of: avatar,
            matching: find.byType(AccountAddressAvatar),
          ),
          findsOneWidget,
        );
        expect(
          tester
              .widget<NftAccountArtwork>(find.byType(NftAccountArtwork))
              .image,
          metadata.image,
        );
        await follow(tester, missing, 'Token account');
        expect(find.byType(TokenAccountDetailView), findsOneWidget);
        expect(find.text('Fern'), findsNWidgets(2));
        await follow(tester, parent.value, 'Fern');
        expect(find.byType(MintDetailView), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Tokens'), findsNothing);
        expect(
          find.widgetWithText(FilledButton, 'Transactions'),
          findsOneWidget,
        );
        expect(
          find.text(metaplex ? 'Token Metadata' : 'Token-2022'),
          findsOneWidget,
        );
        expect(find.text('Supply'), findsOneWidget);
        expect(find.text('A woodland study.'), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Fern'), findsOneWidget);
        expect(find.text('SOL balance'), findsOneWidget);
        expect(find.text('Season'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Season')).dy,
          greaterThan(tester.getBottomLeft(find.text('SOL balance')).dy),
        );
        expect(
          tester
              .widgetList<NftAccountArtwork>(find.byType(NftAccountArtwork))
              .any((art) => art.size == 400 && art.image == metadata.image),
          isTrue,
        );
        expect(tester.takeException(), isNull);
      },
    );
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

  Future<void> pumpUpdates(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  testWidgets('drops previous details when the endpoint or cluster changes', (
    tester,
  ) async {
    final updates = StreamController<Account?>.broadcast();
    addTearDown(updates.close);
    reader.updates[system] = updates.stream;
    final container = await start(tester);
    container.read(routerProvider).go('/tokens/account/${system.toBase58()}');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    void expectLoading() {
      expect(findDetailText('1 SOL'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    }

    expectLoading();
    updates.add(reader.accounts[system]);
    await tester.pumpAndSettle();
    expect(findDetailText('1 SOL'), findsOneWidget);
    expect(findDetailText('1,000,000,000 lamports'), findsOneWidget);
    updates.addError(AccountReadFailed(Exception()));
    await pumpUpdates(tester);
    expect(findDetailText('1 SOL'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await container
        .read(networkRepositoryProvider)
        .saveEndpoint(
          Cluster.mainnet,
          Cluster.devnet.defaultEndpoint,
        );
    await pumpUpdates(tester);
    expectLoading();
    updates.addError(AccountReadFailed(Exception()));
    await pumpUpdates(tester);
    expectLoading();
    updates.add(reader.accounts[system]);
    await tester.pumpAndSettle();
    expect(findDetailText('1 SOL'), findsOneWidget);

    // Both clusters now use the same endpoint.
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await tester.pumpAndSettle();
    final router = container.read(routerProvider);
    expect(router.state.uri.path, const TokenListRoute().location);
    expect(updates.hasListener, isFalse);
    router.go('/tokens/account/${system.toBase58()}');
    await pumpUpdates(tester);
    expectLoading();
    updates.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Account not found on this cluster.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Tokens'), findsOneWidget);
    expect(findDetailText('1 SOL'), findsNothing);
  });

  testWidgets('keeps the data account visible during a new metadata lookup', (
    tester,
  ) async {
    final updates = StreamController<Account?>.broadcast();
    addTearDown(updates.close);
    reader.updates[owner] = updates.stream;
    final container = await start(tester);
    container.read(routerProvider).go('/tokens/account/${owner.toBase58()}');
    await tester.pump();
    updates.add(reader.accounts[owner]);
    await tester.pumpAndSettle();
    expect(findDetailText('1 SOL'), findsOneWidget);

    final lookup = Completer<TokenMetadataAccount?>();
    reader.externalMetadata = lookup.future;
    updates.add(
      Account.data(
        DataAccount.other(
          OtherDataAccount(
            address: owner,
            owner: missing,
            lamports: Lamports(BigInt.zero),
            data: data,
          ),
        ),
      ),
    );
    await pumpUpdates(tester);
    expect(findDetailText('1 SOL'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    lookup.complete(null);
    await tester.pumpAndSettle();
    expect(findDetailText('0 SOL'), findsOneWidget);
    expect(findDetailText('0 lamports'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Tokens'), findsOneWidget);
    expect(findDetailText('1 SOL'), findsNothing);
  });

  for (final width in [400.0, 1360.0]) {
    testWidgets('keeps a scrolled mint through retries at width $width', (
      tester,
    ) async {
      final updates = StreamController<Account?>.broadcast();
      addTearDown(updates.close);
      reader.updates[parent.value] = updates.stream;
      final mints =
          StreamController<Map<MintAccountAddress, MintAccount>>.broadcast();
      addTearDown(mints.close);
      reader.mintUpdates = mints.stream;
      final mint = MintAccount(
        address: parent,
        lamports: lamports,
        data: data,
        program: TokenProgram.token2022,
        mintAuthority: system,
        freezeAuthority: owner,
        supply: TokenAmount(BigInt.one),
        decimals: TokenDecimals(0),
      );
      final account = Account.data(DataAccount.mint(mint));
      final container = await start(tester, width: width, height: 470);
      container
          .read(routerProvider)
          .go('/tokens/account/${parent.value.toBase58()}');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      updates.add(account);
      await tester.pumpAndSettle();

      final enriched = mint.copyWith(supply: TokenAmount(BigInt.from(42)));
      mints.add({parent: enriched});
      await tester.pumpAndSettle();
      final detail = find.byType(MintDetailView);
      final scrollable = find
          .descendant(
            of: detail,
            matching: find.byType(Scrollable),
          )
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      final offset = position.pixels;
      expect(offset, greaterThan(0));
      final bar = find.descendant(of: detail, matching: find.byType(AppBar));
      final barRect = tester.getRect(bar);
      final progress = find.byType(LinearProgressIndicator);

      void expectSameDetail() {
        expect(detail, findsOneWidget);
        expect(tester.widget<MintDetailView>(detail).mint, enriched);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          tester.state<ScrollableState>(scrollable).position,
          same(position),
        );
        expect(position.pixels, offset);
        expect(tester.getRect(bar), barRect);
      }

      updates.addError(AccountReadFailed(Exception()));
      await pumpUpdates(tester);
      expectSameDetail();
      expect(progress, findsOneWidget);
      expect(tester.getRect(progress).top, barRect.bottom);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expectSameDetail();
      expect(progress, findsOneWidget);
      updates.add(account);
      await tester.pumpAndSettle();
      expectSameDetail();
      expect(progress, findsNothing);

      mints.addError(MintAccountReadFailed(Exception()));
      await pumpUpdates(tester);
      expectSameDetail();
      expect(progress, findsOneWidget);
      mints.add({parent: enriched});
      await tester.pumpAndSettle();
      expectSameDetail();
      expect(progress, findsNothing);

      updates.add(null);
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(find.text('Account not found on this cluster.'), findsOneWidget);
    });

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
        expect(
          find.widgetWithText(FilledButton, 'Transactions'),
          findsOneWidget,
        );
        const title = 'Token multisig account';
        final tile = find.widgetWithText(AccountListTile, title);
        expect(
          find.descendant(of: tile, matching: findDetailText('1 of 2')),
          findsNothing,
        );
        expect(
          find.descendant(of: tile, matching: find.text(multisig.toBase58())),
          findsOneWidget,
        );
        await follow(tester, multisig, title);
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
        expect(
          find.widgetWithText(FilledButton, 'Transactions'),
          findsOneWidget,
        );
        expect(find.text('SOL balance'), findsOneWidget);
        expect(findDetailText('1 SOL'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Tokens'), findsOneWidget);
        expect(find.text('Required signatures'), findsOneWidget);
        expect(findDetailText('1 of 2'), findsOneWidget);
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
        expect(findDetailText('1 SOL'), findsOneWidget);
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
        expect(find.text('SOL balance'), findsOneWidget);
        final tokens = find.widgetWithText(FilledButton, 'Tokens');
        expect(tokens, findsOneWidget);
        final transactions = find.widgetWithText(FilledButton, 'Transactions');
        expect(transactions, findsOneWidget);
        expect(findDetailText('3 bytes'), findsOneWidget);
        expect(
          find.byType(TokenListView),
          width > 1000 ? findsOneWidget : findsNothing,
        );
        await follow(tester, SystemAccount.programId, 'Program account');
        expect(find.byType(ProgramDetailView), findsOneWidget);
        expect(findDetailText('1,000,000,000 lamports'), findsOneWidget);
        expect(transactions, findsOneWidget);
        expect(tokens, findsNothing);
        final programPath = router.state.uri;
        await tester.tap(transactions);
        await tester.pumpAndSettle();
        final card = find.widgetWithText(
          Card,
          SystemAccount.programId.toBase58(),
        );
        expect(
          find.descendant(of: card, matching: find.byType(ProgramAvatar)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('Program account')),
          findsOneWidget,
        );
        expect(find.text('No transactions.'), findsOneWidget);
        expect(find.byType(TokenListView), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri, programPath);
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
        expect(findDetailText('1,000,000,000 lamports'), findsOneWidget);
        expect(find.text('Owner program'), findsOneWidget);
        expect(transactions, findsOneWidget);
        const notFound = 'Account not found on this cluster.';
        expectTypeAvatar(tester, notFound, Icons.search_off);
        final avatar = find.widgetWithIcon(CircleAvatar, Icons.search_off);
        expect(
          tester.widget<CircleAvatar>(avatar).backgroundColor,
          Theme.of(tester.element(avatar)).colorScheme.surfaceContainerLowest,
        );
        await follow(tester, missing, notFound);
        expect(find.text(notFound), findsOneWidget);
        expect(find.text('SOL balance'), findsNothing);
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

  testWidgets('distinguishes wrapped SOL reserves and unscaled token amounts', (
    tester,
  ) async {
    final address = key(6);
    final token = TokenAccount(
      address: TokenAccountAddress(address),
      lamports: Lamports(BigInt.from(1002039280)),
      data: data,
      owner: wallet.address,
      program: TokenProgram.original,
      mint: MintAccountAddress(
        AccountAddress.fromBase58(
          'So11111111111111111111111111111111111111112',
        ),
      ),
      amount: TokenAmount(BigInt.from(1000000000)),
      isNative: Lamports(BigInt.from(2039280)),
      delegate: system,
      delegatedAmount: TokenAmount(BigInt.from(123456789)),
      closeAuthority: owner,
      isAssociated: false,
    );
    reader.accounts[address] = Account.data(DataAccount.token(token));
    final container = await start(tester);
    final router = container.read(routerProvider);
    router.go('/tokens/account/${address.toBase58()}');
    await tester.pumpAndSettle();

    for (final text in [
      'Amount (base units)',
      '1,000,000,000',
      'SOL balance',
      '1.00203928 SOL',
      'Is native',
      'Yes',
      'Rent-exempt reserve',
      '0.00203928 SOL',
      '2,039,280 lamports',
    ]) {
      expect(findDetailText(text), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Close authority'));
    await tester.pumpAndSettle();
    expect(find.text('Delegated amount (base units)'), findsOneWidget);
    expect(find.text('123,456,789'), findsOneWidget);
    await follow(tester, owner, 'Data account');
    expect(find.text('Data size'), findsOneWidget);
  });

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
        lamports: Lamports(BigInt.from(2039280)),
        data: data,
        owner: system,
        program: TokenProgram.original,
        mint: mintAddress,
        amount: TokenAmount(BigInt.from(1250)),
        delegate: owner,
        delegatedAmount: TokenAmount(BigInt.from(345)),
        isAssociated: true,
      );
      reader.accounts[tokenAddress] = Account.data(DataAccount.token(token));
      reader.accounts[mintAddress.value] = Account.data(
        DataAccount.mint(
          MintAccount(
            address: mintAddress,
            lamports: Lamports(BigInt.from(1461600)),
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
            lamports: Lamports(BigInt.from(5616720)),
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
      final updates = StreamController<Account?>.broadcast();
      addTearDown(updates.close);
      reader.updates[tokenAddress] = updates.stream;
      await tester.pump(const Duration(seconds: 1));
      updates.add(reader.accounts[tokenAddress]);
      await tester.pumpAndSettle();
      expect(findDetailText('12.5 OTHER'), findsOneWidget);
      expect(findDetailText('3.45 OTHER'), findsOneWidget);
      expect(
        find.widgetWithText(AccountListTile, 'Data account'),
        findsOneWidget,
      );
      expect(findDetailText('0.00203928 SOL'), findsOneWidget);
      expect(findDetailText('2,039,280 lamports'), findsOneWidget);
      for (final text in ['12.5 OTHER', '3.45 OTHER', '0.00203928 SOL']) {
        final label = find.ancestor(
          of: findDetailText(text),
          matching: find.byType(TokenAmountLabel),
        );
        final theme = Theme.of(tester.element(label));
        final style = tester.widget<TokenAmountLabel>(label).symbolStyle;
        expect(style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
        expect(style?.color, theme.colorScheme.onSurfaceVariant);
      }
      updates.addError(AccountReadFailed(Exception()));
      await pumpUpdates(tester);
      expect(findDetailText('12.5 OTHER'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      updates.add(
        Account.data(
          DataAccount.token(
            token.copyWith(
              amount: TokenAmount(BigInt.from(2500)),
              lamports: Lamports(BigInt.from(2039281)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(findDetailText('25 OTHER'), findsOneWidget);
      expect(findDetailText('0.002039281 SOL'), findsOneWidget);
      expect(findDetailText('2,039,281 lamports'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      final mintTile = find.widgetWithText(AccountListTile, 'Other mint');
      final mintAvatar = find.descendant(
        of: mintTile,
        matching: find.byType(TokenAvatar),
      );
      expect(
        tester.widget<TokenAvatar>(mintAvatar).info.symbol,
        metadata.symbol,
      );
      await follow(tester, mintAddress.value, 'Other mint');
      expect(find.text('Supply'), findsOneWidget);
      expect(findDetailText('0.0014616 SOL'), findsOneWidget);
      expect(findDetailText('1,461,600 lamports'), findsOneWidget);
      final tokenAvatar = find.descendant(
        of: find.widgetWithText(AccountListTile, 'Token account'),
        matching: find.byType(TokenAccountAvatar),
      );
      expect(tester.widget<TokenAccountAvatar>(tokenAvatar).owner, token.owner);
      expect(tester.getSize(tokenAvatar), const Size.square(36));
      expectTypeAvatar(
        tester,
        'Token metadata account',
        Icons.description_outlined,
      );
      await follow(tester, pda, 'Token metadata account');
      expect(find.text('Other mint'), findsNWidgets(2));
      expect(mintTile, findsOneWidget);
      expect(findDetailText('0.00561672 SOL'), findsOneWidget);
      expect(findDetailText('5,616,720 lamports'), findsOneWidget);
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
      expect(findDetailText('1 SOL'), findsOneWidget);

      router.go('/tokens/account/${pda.toBase58()}');
      await tester.pumpAndSettle();
      expect(find.byType(MetadataAccountDetailView), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Transactions'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Tokens'), findsNothing);
      expect(mintTile, findsOneWidget);
    },
  );
}
