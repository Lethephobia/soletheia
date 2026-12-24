import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kSecondaryMouseButton;
import 'package:flutter/semantics.dart'
    show CustomSemanticsAction, SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        AppBar,
        BackButton,
        Badge,
        BorderRadius,
        BoxDecoration,
        CircleAvatar,
        CircularProgressIndicator,
        CustomScrollView,
        DecoratedSliver,
        DefaultTextStyle,
        Divider,
        EditableText,
        FilledButton,
        IconButton,
        Icons,
        LinearProgressIndicator,
        ListTile,
        Material,
        MenuItemButton,
        Offset,
        Radius,
        RawScrollbar,
        SearchBar,
        SelectionContainer,
        Size,
        SliverAppBar,
        Tab,
        TargetPlatform,
        Text,
        TextOverflow,
        Theme,
        Tooltip;
import 'package:soletheia/account/account_list_tile.dart';
import 'package:soletheia/account/account_summary_card.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/program.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/program_idl_detail/program_idl_json_view_model.dart';
import 'package:soletheia/view/program_idl_detail/program_idl_type_label.dart';
import 'package:soletheia/view/program_idl_reference/program_idl_reference_card.dart';
import 'package:soletheia/view/program_idl_reference/program_idl_search_group.dart';
import 'package:soletheia/view/program_idl_reference/program_idl_search_tile.dart';
import 'package:soletheia/view/program_idl_reference/program_idl_search_view.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
import '../../support/wallet_account_test_container.dart';

class _SearchHistory implements ProgramIdlSearchHistoryRepository {
  final entries = <ProgramIdlSearch>[];
  final updates = StreamController<List<ProgramIdlSearch>>.broadcast();

  @override
  Stream<List<ProgramIdlSearch>> watchRecent(
    Cluster cluster,
    AccountAddress program,
  ) async* {
    yield [...entries];
    yield* updates.stream;
  }

  @override
  Future<void> record(
    Cluster cluster,
    AccountAddress program,
    ProgramIdlSearch search,
  ) async {
    entries.remove(search);
    entries.insert(0, search);
    updates.add([...entries]);
  }

  @override
  Future<void> remove(
    Cluster cluster,
    AccountAddress program,
    ProgramIdlSearch search,
  ) async {
    entries.remove(search);
    updates.add([...entries]);
  }
}

class _Metadata implements ProgramMetadataReader {
  const _Metadata(this.records);

  final Stream<Map<AccountAddress, ProgramMetadata>> Function() records;

  @override
  Stream<Map<AccountAddress, ProgramMetadata>> watchMany(
    Set<AccountAddress> programs,
  ) {
    return records();
  }
}

class _Idls implements ProgramIdlReader {
  final updates = StreamController<ProgramIdl?>.broadcast();
  final requests = <AccountAddress>[];

  @override
  Stream<Map<AccountAddress, ProgramIdl?>> watchMany(Set<AccountAddress> keys) {
    requests.addAll(keys);
    return updates.stream.map((value) => {for (final key in keys) key: value});
  }

  @override
  Stream<ProgramIdl?> watch(AccountAddress program) {
    requests.add(program);
    return updates.stream;
  }
}

void main() {
  final address = TokenProgram.token2022.address;
  final id = address.toBase58();
  final parent = AccountAddress(Uint8List(32)..last = 21);
  final account = AccountAddress(Uint8List(32)..last = 22);
  final authority = AccountAddress(Uint8List(32)..last = 23);
  final location = '/tokens/account/${parent.toBase58()},$id';
  final document = ProgramIdl(
    address: account,
    authority: authority,
    source: ProgramIdlSource.canonicalPmp,
    name: ProgramName('Token reference'),
    version: '1.2.3',
    instructions: const [
      ProgramIdlInstruction.anchor(
        name: 'initializeMint',
        docs: ['Initialize a new mint.'],
        args: [
          ProgramIdlField(
            name: 'config',
            type: ProgramIdlType.vec(ProgramIdlType.defined(name: 'MintType')),
          ),
        ],
        accounts: [
          ProgramIdlInstructionAccount.single(
            name: 'authority',
            signer: true,
            writable: true,
          ),
        ],
        returns: ProgramIdlType.primitive('u64'),
      ),
    ],
    accounts: const [ProgramIdlAccount.anchor(name: 'Mint')],
    types: const [
      ProgramIdlTypeDef(
        name: 'MintType',
        type: ProgramIdlType.struct([
          ProgramIdlField(
            name: 'decimals',
            type: ProgramIdlType.primitive('u8'),
          ),
        ]),
      ),
      ProgramIdlTypeDef(
        name: 'Mint',
        type: ProgramIdlType.struct([
          ProgramIdlField(
            name: 'supply',
            type: ProgramIdlType.primitive('u64'),
          ),
        ]),
      ),
    ],
    events: const [ProgramIdlEvent.anchor(name: 'MintCreated')],
    errors: const [
      ProgramIdlErrorCode(name: 'BadMint', code: 6000, msg: 'Bad mint'),
    ],
    json: const ProgramIdlJson(
      '{"instructions":[{"name":"initializeMint"}],"limit":18446744073709551615}',
    ),
  );
  late _Idls reader;
  late _SearchHistory history;

  Future<ProviderContainer> start(
    WidgetTester tester,
    double width, {
    ProgramMetadataReader? metadata,
    bool nested = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
    history = _SearchHistory();
    addTearDown(history.updates.close);
    reader = _Idls();
    addTearDown(reader.updates.close);
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: parent),
    );
    final chain = TestChainAccounts([]);
    chain.accounts[address] = Account.program(
      ProgramAccount.deployed(
        address: address,
        owner: AccountAddress(Uint8List(32)..last = 24),
        lamports: Lamports(BigInt.one),
        data: AccountData(Uint8List(0)),
      ),
    );
    final container = await walletAccountTestContainer(
      repository: repository,
      accountReader: (_) => chain,
      programIdlReader: (_) => reader,
      idlHistory: history,
      programMetadataReader: metadata == null ? null : (_) => metadata,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(reader.requests, isEmpty);
    final router = container.read(routerProvider);
    if (nested) {
      final account =
          '/tokens/account/${parent.toBase58()}/tokens/mint/$id/account/${parent.toBase58()}';
      router.go(account);
      await tester.pumpAndSettle();
      router.push<void>('$account/transactions/tx/account/$id');
    } else {
      router.go(location);
    }
    await tester.pumpAndSettle();
    expect(reader.requests, [address]);
    reader.updates.add(null);
    await tester.pumpAndSettle();
    expect(find.text('IDL'), findsNothing);
    reader.updates.add(document);
    await tester.pumpAndSettle();
    final tile = find.widgetWithText(TokenDetailTile, 'Canonical PMP');
    final heading = find.widgetWithText(TokenFieldLabel, 'IDL');
    expect(heading, findsOneWidget);
    expect(tile, findsOneWidget);
    final avatar = find.descendant(
      of: tile,
      matching: find.widgetWithIcon(CircleAvatar, Icons.data_object),
    );
    expect(tester.getSize(avatar), const Size.square(36));
    final colors = Theme.of(tester.element(tile)).colorScheme;
    final circle = tester.widget<CircleAvatar>(avatar);
    expect(circle.backgroundColor, colors.surfaceContainerLowest);
    expect(circle.foregroundColor, colors.onSurfaceVariant);
    expect(
      tester.getBottomLeft(find.text('IDL')).dy,
      lessThan(tester.getTopLeft(tile).dy),
    );
    expect(
      find.descendant(of: tile, matching: find.text(account.toBase58())),
      findsOneWidget,
    );
    expect(find.widgetWithText(Tooltip, account.toBase58()), findsNothing);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'shares the IDL name between program rows, detail and transactions',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 1400);
      addTearDown(tester.view.reset);
      final idls = _Idls();
      addTearDown(idls.updates.close);
      final records =
          StreamController<Map<AccountAddress, ProgramMetadata>>.broadcast();
      addTearDown(records.close);
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: parent),
      );
      final chain = TestChainAccounts([
        FungibleTokenHolding(
          mintAccount: MintAccount(
            address: MintAccountAddress(parent),
            program: TokenProgram.token2022,
            mintAuthority: address,
            lamports: Lamports(BigInt.one),
            data: AccountData(Uint8List(0)),
            supply: TokenAmount(BigInt.one),
            decimals: TokenDecimals(0),
          ),
          accounts: const [],
        ),
      ]);
      final container = await walletAccountTestContainer(
        repository: repository,
        accountReader: (_) => chain,
        mintReader: chain.mintReader,
        programIdlReader: (_) => idls,
        programMetadataReader: (_) => _Metadata(() => records.stream),
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      container.read(routerProvider).go('/tokens/account/${parent.toBase58()}');
      await tester.pumpAndSettle();
      records.add({});
      await tester.pumpAndSettle();
      expect(idls.requests, [address]);
      idls.updates.add(document.copyWith(name: const ProgramName('  Token  ')));
      await tester.pumpAndSettle();
      final tile = find.widgetWithText(TokenProgramTile, 'Token');
      expect(tile, findsOneWidget);
      expect(find.widgetWithText(AccountListTile, 'Token'), findsOneWidget);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SliverAppBar, 'Token'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, 'Transactions'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AccountSummaryCard, 'Token'),
        findsOneWidget,
      );

      final published = ProgramMetadata(
        address: account,
        authority: authority,
        mutable: true,
        name: const ProgramName('Published name'),
      );
      records.add({address: published});
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AccountSummaryCard, 'Published name'),
        findsOneWidget,
      );
      records.add({address: published.copyWith(name: const ProgramName('  '))});
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AccountSummaryCard, 'Token'),
        findsOneWidget,
      );
      idls.updates.add(document.copyWith(name: const ProgramName('  ')));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AccountSummaryCard, 'Program account'),
        findsOneWidget,
      );
      expect(idls.requests, [address]);
    },
  );

  Finder memberSurface(String name) {
    return find
        .ancestor(of: find.text(name), matching: find.byType(Material))
        .first;
  }

  for (final width in [390.0, 1280.0]) {
    testWidgets('keeps nested transactions underneath the IDL at $width', (
      tester,
    ) async {
      final container = await start(tester, width, nested: true);
      final router = container.read(routerProvider);
      final url = router.state.uri.path;
      expect(url, endsWith('/transactions/tx/account/$id/idl'));
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '$url/overview');
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, url);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, endsWith('/transactions/tx/account/$id'));
      expect(find.byType(ProgramDetailView), findsOneWidget);
    });

    testWidgets(
      'opens the current program IDL and returns to the linked account at $width',
      (tester) async {
        final container = await start(tester, width);
        final router = container.read(routerProvider);
        expect(router.state.uri.path, endsWith('/idl'));
        expect(find.byType(ProgramIdlReferenceView), findsOneWidget);
        expect(find.text('IDL reference'), findsOneWidget);
        final searchBar = find.byType(SearchBar);
        expect(searchBar, findsOneWidget);
        expect(
          tester.widget<SearchBar>(searchBar).backgroundColor?.resolve({}),
          Theme.of(tester.element(searchBar))
              .colorScheme
              .surfaceContainerHighest,
        );
        expect(find.byType(ProgramIdlOverviewView), findsNothing);
        expect(
          find.byType(DetailPanePlaceholder),
          width < 840 ? findsNothing : findsOneWidget,
        );
        final card = find.byType(ProgramIdlReferenceCard);
        final name = find.widgetWithText(
          ProgramIdlReferenceCard,
          'Token reference',
        );
        final programId = find.descendant(of: card, matching: find.text(id));
        expect(name, findsOneWidget);
        final version = find.descendant(
          of: card,
          matching: find.text('v1.2.3'),
        );
        final title = find.descendant(
          of: card,
          matching: find.text('Token reference'),
        );
        final theme = Theme.of(tester.element(card));
        expect(
          tester.getTopLeft(version).dx,
          closeTo(tester.getTopRight(title).dx + 8, 0.01),
        );
        expect(
          tester.widget<Text>(version).style,
          theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
        expect(
          find.descendant(of: card, matching: find.byType(ProgramAvatar)),
          findsOneWidget,
        );
        expect(tester.widget<Text>(programId).overflow, TextOverflow.ellipsis);
        expect(
          tester.getBottomLeft(card).dy,
          lessThan(tester.getTopLeft(searchBar).dy),
        );
        final jsonButton = find.widgetWithText(FilledButton, 'JSON');
        final overviewButton = find.widgetWithText(FilledButton, 'Overview');
        expect(
          tester.getCenter(jsonButton).dy,
          tester.getCenter(overviewButton).dy,
        );
        expect(
          tester.getBottomLeft(jsonButton).dy,
          lessThan(tester.getTopLeft(searchBar).dy),
        );
        expect(find.byTooltip('View JSON'), findsNothing);
        expect(
          tester.getBottomLeft(programId).dy,
          lessThan(tester.getTopLeft(overviewButton).dy),
        );
        await tester.tap(overviewButton);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, endsWith('/idl/overview'));
        expect(find.byType(DetailPanePlaceholder), findsNothing);
        expect(find.byType(ProgramIdlOverviewView), findsOneWidget);
        expect(
          find.widgetWithIcon(IconButton, Icons.data_object),
          findsNothing,
        );
        final overview = find.byType(ProgramIdlOverviewView);
        expect(find.text('Program name'), findsNothing);
        final appBar = find.descendant(
          of: overview,
          matching: find.byType(SliverAppBar),
        );
        expect(
          find.descendant(of: appBar, matching: find.text('Token reference')),
          findsWidgets,
        );
        expect(
          find.descendant(of: appBar, matching: find.byType(ProgramAvatar)),
          findsWidgets,
        );
        expect(find.text('Program ID'), findsOneWidget);
        expect(
          find.descendant(of: overview, matching: find.text(id)),
          findsOneWidget,
        );
        expect(find.byTooltip('Copy program ID'), findsOneWidget);
        expect(find.text('Program version'), findsNothing);
        expect(find.text('1.2.3'), findsNothing);
        expect(
          find.descendant(of: appBar, matching: find.text('v1.2.3')),
          findsWidgets,
        );
        expect(find.text('IDL account address'), findsOneWidget);
        expect(find.byTooltip('Copy IDL account address'), findsOneWidget);
        expect(find.text('IDL authority address'), findsOneWidget);
        expect(find.byTooltip('Copy IDL authority address'), findsOneWidget);
        expect(find.text(account.toBase58()), findsOneWidget);
        expect(find.text(authority.toBase58()), findsOneWidget);
        expect(
          SelectionContainer.maybeOf(
            tester.element(find.text(account.toBase58())),
          ),
          isNotNull,
        );
        expect(
          SelectionContainer.maybeOf(
            tester.element(find.text('Canonical PMP')),
          ),
          isNull,
        );
        expect(reader.requests, [address]);
        await tester.tap(
          find.descendant(
            of: find.byType(ProgramIdlOverviewView),
            matching: find.byType(BackButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, endsWith('/idl'));
        expect(
          find.byType(DetailPanePlaceholder),
          width < 840 ? findsNothing : findsOneWidget,
        );
        for (final (heading, name) in [
          ('Instructions', 'initializeMint'),
          ('Accounts', 'Mint'),
          ('Types', 'MintType'),
          ('Events', 'MintCreated'),
          ('Errors', 'Bad mint'),
        ]) {
          final title = find.widgetWithText(Tab, heading);
          await tester.ensureVisible(title);
          await tester.pumpAndSettle();
          await tester.tap(title);
          await tester.pumpAndSettle();
          expect(find.text(name), findsOneWidget);
          expect(
            SelectionContainer.maybeOf(tester.element(find.text(name))),
            isNull,
          );
          if (heading == 'Errors') {
            expect(find.text('BadMint'), findsOneWidget);
            expect(find.text('6000'), findsOneWidget);
          }
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(ProgramDetailView), findsOneWidget);
        expect(find.text('IDL'), findsOneWidget);
        expect(reader.requests, [address]);
        reader.updates.add(null);
        await tester.pumpAndSettle();
        expect(find.text('IDL'), findsNothing);
        router.go('/tokens');
        await tester.pumpAndSettle();
        expect(reader.updates.hasListener, isFalse);
      },
    );
  }

  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'follows a nested type and returns to its instruction at $width',
      (tester) async {
        final container = await start(tester, width);
        final router = container.read(routerProvider);
        final titleSize = DefaultTextStyle.of(
          tester.element(find.text('initializeMint')),
        ).style.fontSize;
        await tester.tap(find.text('initializeMint'));
        await tester.pumpAndSettle();
        expect(
          router.state.uri.path,
          endsWith('/idl/instructions/initializeMint'),
        );
        expect(
          find.widgetWithText(ProgramIdlDetailView, 'Initialize a new mint.'),
          findsOneWidget,
        );
        expect(
          DefaultTextStyle.of(tester.element(find.text('config')))
              .style
              .fontSize,
          titleSize,
        );
        final config = tester.getRect(find.text('config'));
        final type = tester.getRect(find.byType(ProgramIdlTypeLabel).first);
        final argument = memberSurface('config');
        for (final label in ['Arguments', 'Accounts', 'Returns']) {
          expect(find.widgetWithText(TokenFieldLabel, label), findsOneWidget);
        }
        expect(
          tester.getRect(argument).top -
              tester.getRect(find.text('Arguments')).bottom,
          4,
        );
        expect(type.left, config.left);
        expect(type.top, greaterThanOrEqualTo(config.bottom));
        expect(
          tester
              .widget<ListTile>(find.widgetWithText(ListTile, 'config'))
              .subtitle,
          isA<ProgramIdlTypeLabel>(),
        );
        expect(
          tester.widget<Material>(argument).borderRadius,
          BorderRadius.circular(16),
        );
        final authority = tester.getRect(find.text('authority'));
        final flags = tester.getRect(find.text('Signer · Writable'));
        expect(flags.left, authority.left);
        expect(flags.top, greaterThanOrEqualTo(authority.bottom));
        expect(
          find.widgetWithText(ListTile, 'Signer · Writable'),
          findsOneWidget,
        );
        expect(find.text('Returns'), findsOneWidget);
        await tester.tap(find.text('MintType'));
        await tester.pumpAndSettle();
        final field = tester.getRect(find.text('decimals'));
        final fieldType = tester.getRect(find.byType(ProgramIdlTypeLabel));
        expect(fieldType.left, field.left);
        expect(fieldType.top, greaterThanOrEqualTo(field.bottom));
        expect(find.widgetWithText(ListTile, 'decimals'), findsOneWidget);
        expect(router.state.uri.queryParametersAll['types'], ['MintType']);
        await tester.tap(
          find.descendant(
            of: find.byType(ProgramIdlDetailView),
            matching: find.byType(BackButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(ProgramIdlDetailView, 'Initialize a new mint.'),
          findsOneWidget,
        );
        expect(router.state.uri.queryParametersAll['types'], isNull);
        await tester.tap(
          find.descendant(
            of: find.byType(ProgramIdlDetailView),
            matching: find.byType(BackButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, endsWith('/idl'));
        expect(reader.requests, [address]);
      },
    );
  }

  for (final width in [390.0, 1280.0]) {
    testWidgets('shows ordered Anchor seeds below PDA flags at $width', (
      tester,
    ) async {
      final container = await start(tester, width);
      reader.updates.add(
        document.copyWith(
          instructions: [
            ProgramIdlInstruction.anchor(
              name: 'deposit',
              accounts: [
                ProgramIdlInstructionAccount.composite(
                  name: 'group',
                  accounts: [
                    ProgramIdlInstructionAccount.single(
                      name: 'vault',
                      writable: true,
                      docs: const ['Holds the tokens.'],
                      pda: ProgramIdlPda(
                        seeds: const [
                          ProgramIdlSeed.constant([118, 97, 117, 108, 116]),
                          ProgramIdlSeed.account(path: 'authority'),
                          ProgramIdlSeed.arg('config.id'),
                          ProgramIdlSeed.constant([255, 0]),
                        ],
                        program: ProgramIdlSeed.constant(address.bytes),
                      ),
                    ),
                  ],
                ),
                const ProgramIdlInstructionAccount.single(
                  name: 'empty',
                  pda: ProgramIdlPda(seeds: []),
                ),
                const ProgramIdlInstructionAccount.single(name: 'ordinary'),
              ],
            ),
          ],
        ),
      );
      container.read(routerProvider).go('$location/idl/instructions/deposit');
      await tester.pumpAndSettle();
      final tile = find.widgetWithText(ListTile, 'group.vault');
      expect(find.widgetWithText(ListTile, 'PDA · Writable'), findsOneWidget);
      expect(find.text('PDA · Read-only'), findsOneWidget);
      expect(find.text('Read-only'), findsOneWidget);
      expect(find.text('Seeds'), findsNWidgets(2));
      expect(find.text('[]'), findsOneWidget);
      expect(find.text('Derivation program'), findsOneWidget);
      expect(find.widgetWithText(ProgramIdlDetailView, id), findsOneWidget);
      final seeds = find.text(
        '["vault", accounts.authority, args.config.id, 0xff00]',
      );
      expect(
        tester.getRect(seeds).top,
        greaterThan(tester.getRect(tile).bottom),
      );
      expect(
        tester.getRect(seeds).left,
        tester.getRect(find.text('group.vault')).left,
      );
      expect(
        tester.getRect(seeds).top,
        greaterThan(tester.getRect(find.text('Holds the tokens.')).bottom),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'resolves Codama bindings in declaration order and keeps foreign links symbolic',
    (tester) async {
      final container = await start(tester, 390);
      reader.updates.add(
        document.copyWith(
          pdas: const {
            'vault': ProgramIdlPda(
              seeds: [
                ProgramIdlSeed.value(ProgramIdlValue.string('vault')),
                ProgramIdlSeed.variable('owner'),
                ProgramIdlSeed.variable('id'),
              ],
              program: ProgramIdlSeed.account(path: 'original'),
            ),
          },
          instructions: const [
            ProgramIdlInstruction.codama(
              name: 'deposit',
              accounts: [
                ProgramIdlInstructionAccount.codama(
                  name: 'vault',
                  isWritable: true,
                  isSigner: ProgramIdlSigner.notRequired,
                  defaultValue: ProgramIdlValue.pda(
                    name: 'vault',
                    seeds: {
                      'id': ProgramIdlValue.argument('config.id'),
                      'owner': ProgramIdlValue.account('authority'),
                    },
                    programId: ProgramIdlValue.account('vaultProgram'),
                  ),
                ),
                ProgramIdlInstructionAccount.codama(
                  name: 'externalVault',
                  isWritable: false,
                  isSigner: ProgramIdlSigner.notRequired,
                  defaultValue: ProgramIdlValue.pda(
                    name: 'vault',
                    program: 'anotherProgram',
                    seeds: {'owner': ProgramIdlValue.account('payer')},
                  ),
                ),
              ],
            ),
          ],
        ),
      );
      container.read(routerProvider).go('$location/idl/instructions/deposit');
      await tester.pumpAndSettle();
      expect(find.text('Default PDA · Writable'), findsOneWidget);
      expect(
        find.text('["vault", accounts.authority, args.config.id]'),
        findsOneWidget,
      );
      expect(find.text('accounts.vaultProgram'), findsOneWidget);
      expect(find.text('accounts.original'), findsNothing);
      expect(
        find.text('anotherProgram.vault(owner = accounts.payer)'),
        findsOneWidget,
      );
      expect(find.text('Seeds'), findsOneWidget);
    },
  );

  testWidgets('follows a Codama account link and its type, retaining the PDA', (
    tester,
  ) async {
    final container = await start(tester, 1280);
    final router = container.read(routerProvider);
    reader.updates.add(
      document.copyWith(
        accounts: const [
          ProgramIdlAccount.codama(
            name: 'Vault',
            pda: 'vault',
            data: ProgramIdlType.defined(name: 'MintType'),
          ),
        ],
        pdas: const {
          'vault': ProgramIdlPda(seeds: [ProgramIdlSeed.variable('owner')]),
        },
        instructions: const [
          ProgramIdlInstruction.codama(
            name: 'deposit',
            accounts: [
              ProgramIdlInstructionAccount.codama(
                name: 'vault',
                accountLink: 'Vault',
                isWritable: true,
                isSigner: ProgramIdlSigner.notRequired,
              ),
            ],
          ),
        ],
      ),
    );
    router.go('$location/idl/instructions/deposit');
    await tester.pumpAndSettle();
    expect(find.text('PDA · Writable'), findsOneWidget);
    expect(find.text('[owner]'), findsOneWidget);
    expect(find.text('Account type'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Vault')).dy,
      lessThan(tester.getTopLeft(find.text('Seeds')).dy),
    );
    final instruction = router.state.uri;
    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();
    expect(find.text('PDA'), findsOneWidget);
    expect(find.text('[owner]'), findsOneWidget);
    final definition = router.state.uri;
    expect(definition.queryParameters['account'], 'Vault');
    await tester.tap(find.text('MintType'));
    await tester.pumpAndSettle();
    expect(find.text('decimals'), findsOneWidget);
    final back = find.descendant(
      of: find.byType(ProgramIdlDetailView),
      matching: find.byType(BackButton),
    );
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(router.state.uri, definition);
    expect(find.text('PDA'), findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(router.state.uri, instruction);
    expect(find.text('PDA · Writable'), findsOneWidget);
  });

  testWidgets('only links explicit, locally resolved account definitions', (
    tester,
  ) async {
    final container = await start(tester, 390);
    final router = container.read(routerProvider);
    reader.updates.add(
      document.copyWith(
        accounts: const [
          ProgramIdlAccount.codama(
            name: 'Vault',
            docs: ['Stores the balance.'],
            data: ProgramIdlType.struct([]),
          ),
        ],
        instructions: [
          ProgramIdlInstruction.codama(
            name: 'deposit',
            accounts: [
              for (final (name, link) in [
                ('source', 'Vault'),
                ('Vault', null),
                ('external', 'anotherProgram.Vault'),
                ('unknown', 'Missing'),
              ])
                ProgramIdlInstructionAccount.codama(
                  name: name,
                  accountLink: link,
                  isWritable: false,
                  isSigner: ProgramIdlSigner.notRequired,
                ),
            ],
          ),
        ],
      ),
    );
    router.go('$location/idl/instructions/deposit');
    await tester.pumpAndSettle();
    expect(find.text('Account type'), findsOneWidget);
    expect(find.text('Seeds'), findsNothing);
    await tester.tap(
      find.descendant(
        of: memberSurface('source'),
        matching: find.text('Vault'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Stores the balance.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('source'), findsOneWidget);
  });

  testWidgets('places notes below argument types and account flags', (
    tester,
  ) async {
    const description =
        'Configuration for the new mint.\n'
        'The options apply to each mint in order.\n'
        'Missing entries use the default settings.\n'
        'All configuration is validated before initialization.';
    await start(tester, 390);
    reader.updates.add(
      document.copyWith(
        instructions: const [
          ProgramIdlInstruction.anchor(
            name: 'initializeMint',
            args: [
              ProgramIdlField(
                name: 'initialMintConfiguration',
                type: ProgramIdlType.option(
                  item: ProgramIdlType.tuple([
                    ProgramIdlType.primitive('pubkey'),
                    ProgramIdlType.primitive('u64'),
                    ProgramIdlType.vec(
                      ProgramIdlType.defined(name: 'MintType'),
                    ),
                  ]),
                ),
                docs: [description],
              ),
              ProgramIdlField(
                name: 'amount',
                type: ProgramIdlType.primitive('u64'),
              ),
            ],
            accounts: [
              ProgramIdlInstructionAccount.composite(
                name: 'vault',
                accounts: [
                  ProgramIdlInstructionAccount.single(
                    name: 'authority',
                    signer: true,
                    docs: ['Approves the operation.'],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('initializeMint'));
    await tester.pumpAndSettle();
    final first = memberSurface('initialMintConfiguration');
    final last = memberSurface('amount');
    expect(
      tester.widget<Material>(first).color,
      Theme.of(tester.element(first)).colorScheme.surfaceContainerLowest,
    );
    expect(
      tester.widget<Material>(first).borderRadius,
      const BorderRadius.vertical(top: Radius.circular(16)),
    );
    expect(
      tester.widget<Material>(last).borderRadius,
      const BorderRadius.vertical(bottom: Radius.circular(16)),
    );
    expect(tester.getRect(last).top - tester.getRect(first).bottom, 2);
    final name = tester.getRect(find.text('initialMintConfiguration'));
    final type = tester.getRect(find.byType(ProgramIdlTypeLabel).first);
    expect(type.left, name.left);
    expect(type.top, greaterThanOrEqualTo(name.bottom));
    final tile = find.widgetWithText(ListTile, 'initialMintConfiguration');
    final singleLineType = tester.getRect(
      find.byType(ProgramIdlTypeLabel).last,
    );
    expect(type.height, greaterThan(singleLineType.height));
    expect(type.bottom, lessThanOrEqualTo(tester.getRect(tile).bottom));
    expect(find.widgetWithText(ListTile, description), findsNothing);
    final docs = tester.getRect(find.text(description));
    expect(docs.top, greaterThanOrEqualTo(tester.getRect(tile).bottom));
    expect(docs.bottom, lessThan(tester.getRect(first).bottom));
    expect(tester.widget<Text>(find.text(description)).maxLines, isNull);
    expect(docs.left, name.left);
    expect(
      find.descendant(
        of: find.byType(ProgramIdlDetailView),
        matching: find.byType(Divider),
      ),
      findsNothing,
    );
    final account = tester.getRect(find.text('vault.authority'));
    final flags = tester.getRect(find.text('Signer · Read-only'));
    final note = tester.getRect(find.text('Approves the operation.'));
    expect(flags.top, greaterThanOrEqualTo(account.bottom));
    expect(
      note.top,
      greaterThanOrEqualTo(
        tester.getRect(find.widgetWithText(ListTile, 'vault.authority')).bottom,
      ),
    );
    expect(note.left, account.left);
    await tester.tap(find.text('MintType'));
    await tester.pumpAndSettle();
    expect(find.text('decimals'), findsOneWidget);
  });

  testWidgets('keeps the IDL tile in place while retrying its lookup', (
    tester,
  ) async {
    final container = await start(tester, 390);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final tile = find.widgetWithText(TokenDetailTile, 'Canonical PMP');
    final bounds = tester.getRect(tile);
    final avatar = find.descendant(
      of: tile,
      matching: find.byType(CircleAvatar),
    );
    final center = tester.getCenter(avatar);
    reader.updates.addError(ProgramIdlReadFailed(Exception()));
    await tester.pump();
    await tester.pump();
    final indicator = find.descendant(
      of: tile,
      matching: find.byType(CircularProgressIndicator),
    );
    expect(tester.getCenter(indicator), center);
    expect(tester.getRect(tile), bounds);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    container.invalidate(
      programIdlProvider(
        id,
        cluster: Cluster.mainnet,
        endpoint: Cluster.mainnet.defaultEndpoint,
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(avatar, findsOneWidget);
    expect(indicator, findsNothing);
    reader.updates.add(document);
    await tester.pumpAndSettle();
    expect(avatar, findsOneWidget);
    expect(indicator, findsNothing);
  });

  testWidgets('limits metadata retry progress to the overview section', (
    tester,
  ) async {
    final updates =
        StreamController<Map<AccountAddress, ProgramMetadata>>.broadcast();
    addTearDown(updates.close);
    await start(tester, 1280, metadata: _Metadata(() => updates.stream));
    await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
    await tester.pumpAndSettle();
    updates.addError(ProgramMetadataReadFailed(Exception()));
    await tester.pump();
    await tester.pump();
    final indicator = find.descendant(
      of: find.byType(ProgramIdlOverviewView),
      matching: find.byType(CircularProgressIndicator),
    );
    expect(indicator, findsOneWidget);
    expect(find.text('Canonical PMP'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    updates.add({});
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
  });

  testWidgets(
    'shows published program metadata and the flexible title in overview',
    (tester) async {
      final metadata = ProgramMetadata(
        address: AccountAddress(Uint8List(32)..last = 31),
        mutable: true,
        name: const ProgramName('Published program'),
        logo: ProgramLogoUri(Uri.https('example.com', 'logo.png')),
        description: const ProgramDescription('Published description'),
        projectUrl: ProgramMetadataUri(Uri.https('example.com', '/project')),
        sourceCode: ProgramMetadataUri(Uri.https('example.com', '/source')),
        version: 'v1.2.3',
        contacts: const ['security@example.com'],
      );
      await start(
        tester,
        390,
        metadata: _Metadata(() => Stream.value({address: metadata})),
      );
      expect(
        find.widgetWithText(ProgramIdlReferenceCard, 'Published program'),
        findsOneWidget,
      );
      expect(
        tester.widget<ProgramAvatar>(find.byType(ProgramAvatar)).logo,
        metadata.logo,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      final overview = find.byType(ProgramIdlOverviewView);
      final appBar = find.descendant(
        of: overview,
        matching: find.byType(SliverAppBar),
      );
      expect(
        find.descendant(of: appBar, matching: find.text('Published program')),
        findsWidgets,
      );
      expect(find.text('Token reference'), findsNothing);
      expect(find.text('Published description'), findsOneWidget);
      expect(find.text('Version'), findsNothing);
      expect(
        find.descendant(of: appBar, matching: find.text('v1.2.3')),
        findsWidgets,
      );
      expect(find.text('https://example.com/project'), findsOneWidget);
      expect(find.text('https://example.com/source'), findsOneWidget);
      expect(find.text('security@example.com'), findsOneWidget);
      expect(find.text('SDK'), findsNothing);
      tester.view.physicalSize = const Size(390, 500);
      await tester.pumpAndSettle();
      await tester.drag(find.text('Program ID'), const Offset(0, -320));
      await tester.pumpAndSettle();
      expect(find.text('v1.2.3'), findsNothing);
      expect(
        find.descendant(of: appBar, matching: find.byType(ProgramAvatar)),
        findsNothing,
      );
      expect(
        find.descendant(of: appBar, matching: find.text('Published program')),
        findsWidgets,
      );
    },
  );

  testWidgets(
    'keeps a prefixed version beside a long name and omits missing versions',
    (tester) async {
      await start(tester, 320);
      final name = 'Long name ' * 10;
      final card = find.byType(ProgramIdlReferenceCard);
      reader.updates.add(
        document.copyWith(name: ProgramName(name), version: 'v1.2.3'),
      );
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ProgramIdlReferenceCard, 'v1.2.3'),
        findsOneWidget,
      );
      expect(
        tester.getTopRight(find.text('v1.2.3')).dx,
        lessThan(tester.getTopRight(card).dx),
      );
      final title = find.text(name.trim());
      expect(tester.widget<Text>(title).overflow, TextOverflow.ellipsis);
      final width = tester.getSize(title).width;
      reader.updates.add(
        document.copyWith(name: ProgramName(name), version: null),
      );
      await tester.pumpAndSettle();
      expect(find.text('v1.2.3'), findsNothing);
      expect(tester.getSize(title).width, greaterThan(width));
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      expect(find.text('v1.2.3'), findsNothing);
      expect(find.text('Program version'), findsNothing);
    },
  );

  testWidgets('copies the program ID even when no program name is available', (
    tester,
  ) async {
    await start(tester, 390);
    reader.updates.add(document.copyWith(name: null));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ProgramIdlReferenceCard, 'Program account'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ProgramIdlReferenceCard, id), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
    await tester.pumpAndSettle();
    expect(find.text('Program name'), findsNothing);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'v1.2.3'), findsOneWidget);
    expect(find.byType(ProgramAvatar), findsNothing);
    expect(find.text(id), findsOneWidget);
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.tap(find.byTooltip('Copy program ID'));
    await tester.pump();
    expect(copied, id);
    expect(find.text('Program ID copied.'), findsOneWidget);
  });

  testWidgets(
    'keeps overview open across pane changes and replaces the selected definition',
    (tester) async {
      final container = await start(tester, 1280);
      final router = container.read(routerProvider);
      await tester.tap(find.text('initializeMint'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      for (final width in [839.0, 840.0, 390.0, 1280.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, endsWith('/idl/overview'));
        expect(find.byType(ProgramIdlOverviewView), findsOneWidget);
        expect(find.byType(DetailPanePlaceholder), findsNothing);
        expect(find.text('IDL authority address'), findsOneWidget);
        expect(
          find.byType(ProgramIdlReferenceView),
          width < 840 ? findsNothing : findsOneWidget,
        );
      }
      await tester.tap(find.text('initializeMint'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ProgramIdlDetailView, 'Initialize a new mint.'),
        findsOneWidget,
      );
      expect(find.byType(ProgramIdlOverviewView), findsNothing);
      expect(reader.requests, [address]);
    },
  );

  Future<void> searchFor(WidgetTester tester, String text) async {
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(ProgramIdlSearchView),
        matching: find.byType(EditableText),
      ),
      text,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('previews IDL documentation in the index and suggestions', (
    tester,
  ) async {
    await start(tester, 390);
    reader.updates.add(
      document.copyWith(
        instructions: const [
          ProgramIdlInstruction.anchor(
            name: 'initializeMint',
            docs: [
              '  Initialize a new mint. ',
              '',
              'Use an existing\naccount.',
            ],
          ),
          ProgramIdlInstruction.anchor(name: 'mintTo', docs: ['   ']),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final index = find.byType(ProgramIdlReferenceView);
    final search = find.byType(ProgramIdlSearchView);
    for (final scope in [index, search]) {
      if (scope == search) await searchFor(tester, 'mint');
      ListTile tile(String title) {
        return tester.widget<ListTile>(
          find.descendant(
            of: scope,
            matching: find.widgetWithText(ListTile, title),
          ),
        );
      }

      final subtitle = tile('initializeMint').subtitle! as Text;
      expect(subtitle.data, 'Initialize a new mint. Use an existing account.');
      expect(subtitle.maxLines, 1);
      expect(subtitle.overflow, TextOverflow.ellipsis);
      expect(tile('mintTo').subtitle, isNull);
      if (scope == search) {
        expect((tile('BadMint').subtitle! as Text).data, 'Bad mint');
        expect((tile('BadMint').trailing! as Text).data, '6000');
      }
    }
  });

  testWidgets(
    'uses matching Anchor type docs in the index, search and history',
    (
      tester,
    ) async {
      await start(tester, 1280);
      reader.updates.add(
        document.copyWith(
          types: const [
            ProgramIdlTypeDef(
              name: 'Mint',
              type: ProgramIdlType.struct([]),
              docs: ['Token supply.'],
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(Tab, 'Accounts'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Token supply.'), findsOneWidget);
      await searchFor(tester, 'supply');
      final matches = find.widgetWithText(
        ProgramIdlSearchTile,
        'Token supply.',
      );
      expect(matches, findsNWidgets(2));
      await tester.tap(matches.first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SearchBar));
      await tester.pumpAndSettle();
      expect(matches, findsOneWidget);
    },
  );

  for (final width in [390.0, 720.0, 839.0, 1280.0]) {
    testWidgets(
      'groups IDL suggestions and reopens the selected definition at $width',
      (tester) async {
        final container = await start(tester, width);
        final router = container.read(routerProvider);
        final anchor = tester.getRect(find.byType(SearchBar));
        await searchFor(tester, 'mint');
        final view = find.byType(ProgramIdlSearchView);
        final field = find.descendant(
          of: view,
          matching: find.byType(SearchBar),
        );
        final colors = Theme.of(tester.element(field)).colorScheme;
        expect(
          tester.widget<SearchBar>(field).backgroundColor?.resolve({}),
          colors.surfaceContainerHigh,
        );
        expect(
          find.descendant(of: view, matching: find.byType(Divider)),
          findsNothing,
        );
        final group = find.byType(ProgramIdlSearchGroup).first;
        final surfaces = find.descendant(
          of: view,
          matching: find.ancestor(
            of: group,
            matching: find.byType(Material),
          ),
        );
        if (width < 600) {
          expect(
            tester.widget<Material>(surfaces).color,
            colors.surfaceContainerLow,
          );
          expect(tester.getSize(surfaces), Size(width, 900));
          expect(
            find.descendant(of: group, matching: find.byType(Material)),
            findsNothing,
          );
        } else {
          expect(surfaces, findsNothing);
          expect(tester.getRect(field), anchor);
          final bounds = tester.getRect(group);
          expect(bounds.left, anchor.left);
          expect(bounds.width, anchor.width);
          expect(bounds.top - anchor.bottom, 2);
          final surface = find.descendant(
            of: group,
            matching: find.byType(Material),
          );
          expect(
            tester.widget<Material>(surface).color,
            colors.surfaceContainerHigh,
          );
        }
        expect(find.byType(Badge), findsNothing);
        expect(find.text('Search for “mint”'), findsOneWidget);
        final matches = find.widgetWithText(ProgramIdlSearchTile, 'Mint');
        expect(matches, findsNWidgets(2));
        await tester.ensureVisible(matches.first);
        await tester.pumpAndSettle();
        await tester.tap(matches.first);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, endsWith('/idl/accounts/Mint'));
        expect(history.entries, [
          const ProgramIdlSearch.entry(
            ProgramIdlCategory.accounts,
            ProgramIdlEntryId('Mint'),
          ),
        ]);
        if (width < 840) {
          router.pop();
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byType(SearchBar));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ProgramIdlSearchGroup>(find.byType(ProgramIdlSearchGroup))
              .heading,
          'Accounts',
        );
        await tester.tap(find.widgetWithText(ProgramIdlSearchTile, 'Mint'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, endsWith('/idl/accounts/Mint'));
        expect(reader.requests, [address]);
      },
    );
  }

  for (final width in [555.0, 720.0]) {
    testWidgets('keeps search responsive while hovering tooltips at $width', (
      tester,
    ) async {
      await start(tester, width);
      await searchFor(tester, 'mint');
      final view = find.byType(ProgramIdlSearchView);
      final back = find.descendant(of: view, matching: find.byType(BackButton));
      final clear = find.descendant(
        of: view,
        matching: find.byTooltip('Clear search'),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(back));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Back', findRichText: true), findsOneWidget);
      await mouse.moveTo(tester.getCenter(clear));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Clear search', findRichText: true), findsOneWidget);

      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(find.byType(ProgramIdlSearchTile), findsNothing);
      await tester.enterText(
        find.descendant(of: view, matching: find.byType(EditableText)),
        '6000',
      );
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ProgramIdlSearchTile, 'BadMint'),
        findsOneWidget,
      );
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(view, findsNothing);
    });
  }

  testWidgets('adapts open search and dismisses without applying a draft', (
    tester,
  ) async {
    final container = await start(tester, 720);
    final router = container.read(routerProvider);
    final view = find.byType(ProgramIdlSearchView);
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    tester.testTextInput.enterText('mint');
    await tester.pumpAndSettle();
    for (final width in [599.0, 600.0, 720.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpAndSettle();
      expect(find.text('Search for “mint”'), findsOneWidget);
      final field = find.descendant(of: view, matching: find.byType(SearchBar));
      final group = find.byType(ProgramIdlSearchGroup).first;
      expect(
        tester.getTopLeft(group).dy - tester.getBottomLeft(field).dy,
        width < 600 ? 8 : 2,
      );
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(view, findsNothing);
    await searchFor(tester, 'mint');
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(view, findsNothing);
    await searchFor(tester, 'mint');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(view, findsNothing);
    expect(router.state.uri.path, endsWith('/idl'));
    expect(history.entries, isEmpty);
    expect(
      tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('keeps the last suggestion accessible above the keyboard', (
    tester,
  ) async {
    final container = await start(tester, 390);
    await searchFor(tester, 'mint');
    tester.view.viewInsets = const FakeViewPadding(bottom: 360);
    await tester.pumpAndSettle();
    final last = find.widgetWithText(ProgramIdlSearchTile, 'BadMint');
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(540));
    tester.view.resetViewInsets();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(
      container.read(routerProvider).state.uri.path,
      endsWith('/idl/errors/6000'),
    );
  });

  testWidgets('dismisses the search overlay when its pane is replaced', (
    tester,
  ) async {
    await start(tester, 839);
    for (final width in [840.0, 839.0]) {
      await searchFor(tester, 'mint');
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpAndSettle();
      expect(find.byType(ProgramIdlSearchView), findsNothing);
      expect(find.byType(SearchBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('does not highlight a same-named type when an account is open', (
    tester,
  ) async {
    final container = await start(tester, 1280);
    final router = container.read(routerProvider);
    router.go('$location/idl/accounts/Mint');
    await tester.pumpAndSettle();
    final tile = find.widgetWithText(ListTile, 'Mint');
    expect(tester.widget<ListTile>(tile).selected, isTrue);

    final types = find.widgetWithText(Tab, 'Types');
    await tester.ensureVisible(types);
    await tester.pumpAndSettle();
    await tester.tap(types);
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(tile).selected, isFalse);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, endsWith('/idl/types/Mint'));
    expect(tester.widget<ListTile>(tile).selected, isTrue);
  });

  testWidgets('cancels edits and supports reusing and removing a saved query', (
    tester,
  ) async {
    await start(tester, 1280);
    await searchFor(tester, '6000');
    await tester.tap(find.text('Search for “6000”'));
    await tester.pumpAndSettle();
    expect(find.byType(Badge), findsOneWidget);
    await searchFor(tester, 'mint');
    await tester.tap(
      find.descendant(
        of: find.byType(ProgramIdlSearchView),
        matching: find.byType(BackButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(history.entries, [const ProgramIdlSearch.query('6000')]);
    expect(find.byType(Badge), findsOneWidget);
    expect(
      tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
      '6000',
    );
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ProgramIdlSearchTile, '6000'));
    await tester.pumpAndSettle();
    expect(find.byType(Badge), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(ProgramIdlSearchTile, '6000'),
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();
    expect(history.entries, [const ProgramIdlSearch.query('6000')]);
    await tester.tap(
      find.widgetWithText(MenuItemButton, 'Remove from history'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProgramIdlSearchGroup), findsNothing);
    expect(history.entries, isEmpty);
  });

  testWidgets(
    'long press offers removal in a compact sheet without selecting',
    (
      tester,
    ) async {
      await start(tester, 390);
      history.entries.add(const ProgramIdlSearch.query('mint'));
      await tester.tap(find.byType(SearchBar));
      await tester.pumpAndSettle();
      final row = find.widgetWithText(ProgramIdlSearchTile, 'mint');
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.close)),
        findsNothing,
      );
      await tester.longPress(row);
      await tester.pumpAndSettle();
      expect(history.entries, [const ProgramIdlSearch.query('mint')]);
      await tester.tap(find.widgetWithText(ListTile, 'Remove from history'));
      await tester.pumpAndSettle();
      expect(history.entries, isEmpty);
      expect(find.byType(ProgramIdlSearchView), findsOneWidget);
      expect(find.byType(Badge), findsNothing);
    },
  );

  testWidgets('opens and dismisses a history menu with the keyboard', (
    tester,
  ) async {
    await start(tester, 1280);
    history.entries.add(const ProgramIdlSearch.query('mint'));
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(find.text('Remove from history'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Remove from history'), findsNothing);
    expect(find.byType(ProgramIdlSearchView), findsOneWidget);
    expect(history.entries, isNotEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pumpAndSettle();
    expect(find.text('Remove from history'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(history.entries, isEmpty);
  });

  testWidgets('exposes a named history removal action to screen readers', (
    tester,
  ) async {
    await start(tester, 390);
    history.entries.add(const ProgramIdlSearch.query('mint'));
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    final node = tester.getSemantics(
      find.widgetWithText(ProgramIdlSearchTile, 'mint'),
    );
    final action = CustomSemanticsAction.getIdentifier(
      const CustomSemanticsAction(label: 'Remove from history'),
    );
    expect(node.getSemanticsData().customSemanticsActionIds, contains(action));
    node.owner!.performAction(node.id, SemanticsAction.customAction, action);
    await tester.pumpAndSettle();
    expect(history.entries, isEmpty);
    expect(find.byType(ProgramIdlSearchView), findsOneWidget);
  });

  testWidgets('keeps the parent path from search through history and detail', (
    tester,
  ) async {
    final container = await start(tester, 1280);
    final router = container.read(routerProvider);
    reader.updates.add(
      document.copyWith(
        instructions: const [
          ProgramIdlInstruction.codama(
            name: 'root',
            subInstructions: [
              ProgramIdlInstruction.codama(
                name: 'write',
                parents: ['root'],
                docs: ['First write.'],
              ),
              ProgramIdlInstruction.codama(
                name: 'group',
                parents: ['root'],
                subInstructions: [
                  ProgramIdlInstruction.codama(
                    name: 'write',
                    parents: ['root', 'group'],
                    docs: ['Second write.'],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await searchFor(tester, 'write');
    const title = 'root › group › write';
    await tester.tap(find.widgetWithText(ProgramIdlSearchTile, title));
    await tester.pumpAndSettle();
    expect(router.state.uri.queryParametersAll['parents'], ['root', 'group']);
    expect(
      find.widgetWithText(ProgramIdlDetailView, 'Second write.'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ProgramIdlDetailView, 'First write.'),
      findsNothing,
    );
    expect(
      history.entries.single,
      const ProgramIdlSearch.entry(
        ProgramIdlCategory.instructions,
        ProgramIdlEntryId('root/group/write'),
      ),
    );
    await tester.tap(find.text('root › write'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ProgramIdlDetailView, 'First write.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ProgramIdlSearchTile, title));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ProgramIdlDetailView, 'Second write.'),
      findsOneWidget,
    );
  });

  testWidgets('groups recent definitions in tab order and preserves recency', (
    tester,
  ) async {
    final container = await start(tester, 1280);
    history.entries.addAll(const [
      ProgramIdlSearch.entry(
        ProgramIdlCategory.types,
        ProgramIdlEntryId('MintType'),
      ),
      ProgramIdlSearch.query('supply'),
      ProgramIdlSearch.entry(
        ProgramIdlCategory.accounts,
        ProgramIdlEntryId('Mint'),
      ),
      ProgramIdlSearch.entry(
        ProgramIdlCategory.types,
        ProgramIdlEntryId('Mint'),
      ),
      ProgramIdlSearch.query('decimals'),
    ]);
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    final groups = find.byType(ProgramIdlSearchGroup);
    expect(
      tester
          .widgetList<ProgramIdlSearchGroup>(groups)
          .map((group) => group.heading),
      [null, 'Accounts', 'Types'],
    );
    expect(
      tester
          .widgetList<ProgramIdlSearchTile>(find.byType(ProgramIdlSearchTile))
          .map((tile) => tile.title),
      ['supply', 'decimals', 'Mint', 'MintType', 'Mint'],
    );
    await tester.longPress(
      find.descendant(
        of: groups.at(1),
        matching: find.byType(ProgramIdlSearchTile),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(MenuItemButton, 'Remove from history'),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<ProgramIdlSearchGroup>(groups)
          .map((group) => group.heading),
      [null, 'Types'],
    );
    await tester.tap(find.widgetWithText(ProgramIdlSearchTile, 'Mint'));
    await tester.pumpAndSettle();
    expect(
      container.read(routerProvider).state.uri.path,
      endsWith('/idl/types/Mint'),
    );
  });

  testWidgets('omits obsolete definitions and resolves error history by code', (
    tester,
  ) async {
    final container = await start(tester, 1280);
    history.entries.addAll([
      const ProgramIdlSearch.entry(
        ProgramIdlCategory.instructions,
        ProgramIdlEntryId('removedInstruction'),
      ),
      const ProgramIdlSearch.entry(
        ProgramIdlCategory.errors,
        ProgramIdlEntryId('6000'),
      ),
    ]);
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramIdlSearchTile), findsOneWidget);
    expect(
      tester
          .widget<ProgramIdlSearchGroup>(find.byType(ProgramIdlSearchGroup))
          .heading,
      'Errors',
    );
    expect(find.widgetWithText(ProgramIdlSearchTile, '6000'), findsOneWidget);
    await tester.tap(find.widgetWithText(ProgramIdlSearchTile, 'BadMint'));
    await tester.pumpAndSettle();
    expect(
      container.read(routerProvider).state.uri.path,
      endsWith('/idl/errors/6000'),
    );
    expect(find.text('Error code'), findsOneWidget);
  });

  testWidgets('shows a badge next to each matching IDL category', (
    tester,
  ) async {
    await start(tester, 390);
    expect(find.byType(Badge), findsNothing);
    await searchFor(tester, 'mint');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.byType(Badge), findsNWidgets(5));
    final types = find.widgetWithText(Tab, 'Types');
    await tester.ensureVisible(types);
    await tester.pumpAndSettle();
    final badge = find.descendant(
      of: types,
      matching: find.widgetWithText(Badge, '2'),
    );
    expect(badge, findsOneWidget);
    expect(
      tester.getTopLeft(badge).dx - tester.getTopRight(find.text('Types')).dx,
      4,
    );
    expect(find.bySemanticsLabel(RegExp('Types, 2 matches')), findsOneWidget);
    await searchFor(tester, '   ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.byType(Badge), findsNothing);
  });

  testWidgets(
    'keeps the detail while filtering and changing tabs and resizing',
    (tester) async {
      final container = await start(tester, 1280);
      final router = container.read(routerProvider);
      await tester.tap(find.text('initializeMint'));
      await tester.pumpAndSettle();
      await searchFor(tester, '6000');
      await tester.tap(find.text('Search for “6000”'));
      await tester.pumpAndSettle();
      expect(find.text('No matching definitions'), findsOneWidget);
      final errors = find.widgetWithText(Tab, 'Errors');
      final badge = find.descendant(
        of: errors,
        matching: find.widgetWithText(Badge, '1'),
      );
      expect(find.byType(Badge), findsOneWidget);
      expect(badge, findsOneWidget);
      await tester.ensureVisible(errors);
      await tester.pumpAndSettle();
      await tester.tap(errors);
      await tester.pumpAndSettle();
      expect(find.text('BadMint'), findsOneWidget);
      expect(badge, findsOneWidget);
      expect(
        find.widgetWithText(ProgramIdlDetailView, 'Initialize a new mint.'),
        findsOneWidget,
      );
      await tester.tap(find.text('BadMint'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, endsWith('/idl/errors/6000'));
      expect(find.text('Error code'), findsOneWidget);
      for (final width in [839.0, 840.0, 390.0, 1280.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpAndSettle();
        expect(find.text('Error code'), findsOneWidget);
        expect(
          find.byType(SearchBar),
          width < 840 ? findsNothing : findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
      expect(find.text('6000'), findsWidgets);
      expect(find.widgetWithText(ListTile, 'BadMint'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.byType(Badge), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(ProgramIdlReferenceAppBar),
          matching: find.byType(BackButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProgramDetailView), findsOneWidget);
      expect(reader.requests, [address]);
    },
  );

  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'restores each index scroll position and resolves Anchor account fields at $width',
      (tester) async {
        await start(tester, width);
        reader.updates.add(
          document.copyWith(
            instructions: [
              for (var i = 0; i < 60; i++)
                ProgramIdlInstruction.anchor(name: 'instruction$i'),
            ],
          ),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.text('instruction6'), const Offset(0, -320));
        await tester.pumpAndSettle();
        expect(
          find.byType(ProgramIdlReferenceCard).hitTestable(),
          findsNothing,
        );
        expect(find.byType(SearchBar).hitTestable(), findsOneWidget);
        final y = tester.getTopLeft(find.text('instruction10')).dy;
        await tester.tap(find.widgetWithText(Tab, 'Accounts'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mint'));
        await tester.pumpAndSettle();
        expect(find.text('supply'), findsOneWidget);
        if (width < 840) {
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        await tester.tap(find.widgetWithText(Tab, 'Instructions'));
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('instruction10')).dy,
          closeTo(y, 0.01),
        );
      },
    );
  }

  testWidgets('opens a Codama definition directly and updates it in place', (
    tester,
  ) async {
    final container = await start(tester, 1280);
    reader.updates.add(
      document.copyWith(
        instructions: const [
          ProgramIdlInstruction.codama(
            name: 'transfer',
            arguments: [
              ProgramIdlField(
                name: 'amount',
                type: ProgramIdlType.number(format: 'u64', endian: 'le'),
              ),
            ],
            accounts: [
              ProgramIdlInstructionAccount.codama(
                name: 'source',
                isWritable: true,
                isSigner: ProgramIdlSigner.either,
              ),
            ],
          ),
        ],
      ),
    );
    container.read(routerProvider).go('$location/idl/instructions/transfer');
    await tester.pumpAndSettle();
    expect(find.text('Optional signer · Writable'), findsOneWidget);
    expect(find.text('amount'), findsOneWidget);
    reader.updates.add(document);
    await tester.pumpAndSettle();
    expect(find.text('Definition unavailable.'), findsOneWidget);
    expect(find.text('initializeMint'), findsOneWidget);
    expect(reader.requests, [address]);
  });

  Future<void> waitForJson(
    WidgetTester tester,
    ProviderContainer container,
    ProgramIdlJson json,
  ) async {
    // Let the real formatting isolate and the widget test's fake clock advance.
    final formatted = programIdlJsonViewModelProvider(json);
    for (var i = 0; i < 100 && container.read(formatted).isLoading; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(container.read(formatted).hasValue, isTrue);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'scrolls to the pane edges without desktop scrollbars',
    (tester) async {
      await start(tester, 1280);
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      final index = find.byType(ProgramIdlReferenceView);
      final detail = find.byType(ProgramIdlOverviewView);
      final scrollbars = find.bySubtype<RawScrollbar>();
      expect(
        find.descendant(of: index, matching: scrollbars),
        findsNothing,
      );
      expect(
        find.descendant(of: detail, matching: scrollbars),
        findsNothing,
      );
      final list = find.descendant(
        of: index,
        matching: find.byType(CustomScrollView),
      );
      final viewport = tester.getRect(list);
      final row = tester.getRect(
        find.widgetWithText(ListTile, 'initializeMint'),
      );
      expect(viewport.right, tester.getRect(detail).left);
      expect(row.left, viewport.left + 16);
      expect(row.right, viewport.right - 16);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'JSON replaces overview in the detail pane and preserves search and tab selection',
    (tester) async {
      final container = await start(tester, 1280);
      final router = container.read(routerProvider);
      await searchFor(tester, '6000');
      await tester.tap(find.text('Search for “6000”'));
      await tester.pumpAndSettle();
      final errors = find.widgetWithText(Tab, 'Errors');
      await tester.ensureVisible(errors);
      await tester.pumpAndSettle();
      await tester.tap(errors);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'JSON'));
      await tester.pump();
      await waitForJson(tester, container, document.json);
      final view = find.byType(ProgramIdlJsonView);
      final index = find.byType(ProgramIdlReferenceView);
      for (final width in [1280.0, 839.0, 840.0, 390.0, 1280.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, endsWith('/idl/json'));
        expect(find.byType(ProgramIdlOverviewView), findsNothing);
        expect(find.byTooltip('Copy IDL JSON'), findsOneWidget);
        if (width < 840) {
          expect(index, findsNothing);
        } else {
          expect(
            tester.getTopRight(index).dx,
            lessThanOrEqualTo(tester.getTopLeft(view).dx),
          );
          expect(find.widgetWithText(ListTile, 'BadMint'), findsOneWidget);
          expect(find.widgetWithText(Badge, '1'), findsOneWidget);
        }
      }
      await tester.tap(
        find.descendant(of: view, matching: find.byType(BackButton)),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, endsWith('/idl'));
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'BadMint'), findsOneWidget);
      expect(reader.requests, [address]);
    },
  );

  testWidgets(
    'copies the original document and formats large integers without rounding',
    (tester) async {
      final container = await start(tester, 390);
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'JSON'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final copy = find.byTooltip('Copy IDL JSON');
      final view = find.byType(ProgramIdlJsonView);
      final progress = find.descendant(
        of: view,
        matching: find.byType(CircularProgressIndicator),
      );
      expect(find.bySemanticsLabel('Formatting IDL JSON'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(
        find.descendant(of: view, matching: find.byType(DecoratedSliver)),
        findsNothing,
      );
      expect(copy, findsNothing);
      final center = tester.getCenter(progress);
      await waitForJson(tester, container, document.json);
      expect(progress, findsNothing);
      expect(copy, findsOneWidget);
      expect(
        find.ancestor(of: copy, matching: find.byType(AppBar)),
        findsNothing,
      );
      await tester.ensureVisible(copy);
      await tester.tap(copy);
      await tester.pump();
      expect(copied, document.json.value);
      expect(find.text('IDL JSON copied.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));

      final jsonLine = find.textContaining('18446744073709551615');
      final scroll = find.descendant(
        of: view,
        matching: find.byType(CustomScrollView),
      );
      final bounds = tester.getRect(scroll);
      expect(center, bounds.center);
      expect(bounds.width, tester.getSize(view).width);
      expect(
        find.descendant(of: view, matching: find.bySubtype<RawScrollbar>()),
        findsNothing,
      );
      final panel = find
          .ancestor(of: jsonLine, matching: find.byType(DecoratedSliver))
          .first;
      final decoration =
          tester.widget<DecoratedSliver>(panel).decoration as BoxDecoration;
      expect(
        decoration.color,
        Theme.of(tester.element(jsonLine)).colorScheme.surfaceContainerLowest,
      );
      final button = find.descendant(
        of: panel,
        matching: find.widgetWithIcon(IconButton, Icons.copy),
      );
      expect(
        tester.getTopRight(button),
        bounds.topRight + const Offset(-20, 20),
      );
      final firstLine = find
          .descendant(of: panel, matching: find.byType(Text))
          .first;
      expect(
        tester.getTopLeft(firstLine),
        bounds.topLeft + const Offset(28, 28),
      );
      expect(SelectionContainer.maybeOf(tester.element(jsonLine)), isNotNull);
      expect(
        SelectionContainer.maybeOf(tester.element(find.text('IDL JSON'))),
        isNull,
      );
    },
  );

  testWidgets('scrolls the copy button and JSON together from the page edge', (
    tester,
  ) async {
    final container = await start(tester, 1280);
    final json = ProgramIdlJson(
      '{"values": [${List.generate(300, (i) => i).join(',')}]}',
    );
    reader.updates.add(document.copyWith(json: json));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'JSON'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await waitForJson(tester, container, json);
    final view = find.byType(ProgramIdlJsonView);
    final scroll = find.descendant(
      of: view,
      matching: find.byType(CustomScrollView),
    );
    final button = find.byTooltip('Copy IDL JSON').hitTestable();
    expect(button, findsOneWidget);
    expect(
      find.descendant(of: view, matching: find.bySubtype<RawScrollbar>()),
      findsNothing,
    );
    final edge = tester.getRect(scroll).centerRight - const Offset(4, 0);
    await tester.dragFrom(edge, const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(button, findsNothing);
    await tester.dragFrom(edge, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(button, findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'drops the old publication when the endpoint or cluster changes',
    (tester) async {
      final container = await start(tester, 1280);
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(
            Cluster.mainnet,
            Cluster.devnet.defaultEndpoint,
          );
      await tester.pump();
      await tester.pump();
      expect(find.text('Canonical PMP'), findsNothing);
      reader.updates.addError(ProgramIdlReadFailed(Exception()));
      await tester.pump();
      await tester.pump();
      expect(find.text('Canonical PMP'), findsNothing);
      reader.updates.add(document);
      await tester.pumpAndSettle();
      expect(find.text('Canonical PMP'), findsOneWidget);

      // A different cluster can use the same URL.
      final router = container.read(routerProvider);
      final overview = router.state.uri;
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const TokenListRoute().location);
      expect(reader.updates.hasListener, isFalse);
      final requests = reader.requests.length;
      router.go(overview.toString());
      await tester.pump();
      await tester.pump();
      expect(reader.requests.length, greaterThan(requests));
      expect(find.text('Canonical PMP'), findsNothing);
      reader.updates.add(null);
      await tester.pumpAndSettle();
      expect(find.text('No IDL available.'), findsOneWidget);
    },
  );

  testWidgets(
    'an error keeps the IDL visible and recovery can replace or remove it',
    (tester) async {
      await start(tester, 1280);
      await tester.tap(find.widgetWithText(FilledButton, 'Overview'));
      await tester.pumpAndSettle();
      reader.updates.addError(ProgramIdlReadFailed(Exception()));
      await tester.pump();
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Canonical PMP'), findsOneWidget);
      reader.updates.add(
        document.copyWith(source: ProgramIdlSource.legacyAnchor),
      );
      await tester.pumpAndSettle();
      expect(find.text('Legacy Anchor'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      reader.updates.add(null);
      await tester.pumpAndSettle();
      expect(find.text('No IDL available.'), findsOneWidget);
      expect(find.text('IDL JSON'), findsNothing);
    },
  );
}
