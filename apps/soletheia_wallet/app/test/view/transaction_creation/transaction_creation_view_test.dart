import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey, SystemChannels;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:soletheia/account/account_address_avatar.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/token/token_account_avatar.dart';
import 'package:soletheia/token/token_avatar.dart';
import 'package:soletheia/transaction/instruction_wallet_tile.dart';
import 'package:soletheia/transaction/transaction_wallet_address.dart';
import 'package:soletheia/transaction/transfer_field_avatar.dart';
import 'package:soletheia/view/transaction_creation.dart';
import 'package:soletheia/view/transaction_creation/transaction_creation_view_model.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
import '../../support/test_mint_account_reader.dart';
import '../../support/wallet_account_test_container.dart';

class _ReviewAccounts extends TestChainAccounts {
  _ReviewAccounts(super.holdings);

  final batches = <Set<AccountAddress>>[];

  @override
  Stream<Account?> watchByAddress(AccountAddress address) async* {
    yield accounts[address];
  }

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) {
    batches.add(addresses);
    return Stream.value({
      for (final address in addresses) address: accounts[address],
    });
  }
}

class _SolReader implements SolBalanceReader {
  final changes = StreamController<Lamports>.broadcast();
  final owners = <AccountAddress>[];

  @override
  Stream<Lamports> watch(AccountAddress owner) async* {
    owners.add(owner);
    yield Lamports(BigInt.from(3000000000));
    yield* changes.stream;
  }
}

class _CurveChecker implements AccountAddressCurveChecker {
  _CurveChecker(this.onCurve);

  final Set<AccountAddress> onCurve;

  @override
  bool isOnCurve(AccountAddress address) {
    return onCurve.contains(address);
  }
}

class _Holdings implements FungibleTokenHoldingReader {
  _Holdings(this.holdings);

  final List<FungibleTokenHolding> holdings;
  final changes = StreamController<List<FungibleTokenHolding>>.broadcast();

  @override
  Stream<List<FungibleTokenHolding>> watchByOwner(AccountAddress owner) async* {
    yield holdings;
    yield* changes.stream;
  }
}

class _DestinationHistory implements TransferDestinationHistoryRepository {
  final entries = <AccountAddress>[];
  final updates = StreamController<List<AccountAddress>>.broadcast();
  final reads = <(Cluster, AccountAddress)>[];
  final removals = <(Cluster, AccountAddress, AccountAddress)>[];

  @override
  Stream<List<AccountAddress>> watchRecent(
    Cluster cluster, {
    required AccountAddress source,
  }) async* {
    reads.add((cluster, source));
    yield [...entries];
    yield* updates.stream;
  }

  @override
  Future<void> record(
    Cluster cluster, {
    required AccountAddress source,
    required AccountAddress destination,
  }) async {
    fail('Draft editing must not record a transfer.');
  }

  @override
  Future<void> remove(
    Cluster cluster, {
    required AccountAddress source,
    required AccountAddress destination,
  }) async {
    removals.add((cluster, source, destination));
    entries.remove(destination);
    updates.add([...entries]);
  }
}

class _AssociatedTokenAccountAddressDeriver
    implements AssociatedTokenAccountAddressDeriver {
  final addresses =
      <
        (AccountAddress, MintAccountAddress, TokenProgram),
        TokenAccountAddress
      >{};

  @override
  Future<TokenAccountAddress> derive({
    required AccountAddress wallet,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
  }) async {
    return addresses.putIfAbsent(
      (wallet, mint, tokenProgram),
      () => TokenAccountAddress(
        AccountAddress(Uint8List(32)..first = addresses.length + 1),
      ),
    );
  }
}

void main() {
  late _AssociatedTokenAccountAddressDeriver associatedAddressDeriver;
  final first = AccountAddress(Uint8List(32)..last = 1);
  final second = AccountAddress(Uint8List(32)..last = 2);
  late ProviderContainer container;
  late _DestinationHistory history;

  AccountAddress address(int n) => AccountAddress(Uint8List(32)..last = n);
  FungibleTokenHolding holding(int id, TokenProgram program, int decimals) {
    final mint = MintAccount(
      address: MintAccountAddress(address(id)),
      decimals: TokenDecimals(decimals),
      program: program,
      lamports: Lamports(BigInt.zero),
      data: AccountData(Uint8List(0)),
      supply: TokenAmount(BigInt.from(5000000)),
    );
    final ata = TokenAccount(
      address: TokenAccountAddress(address(id + 1)),
      owner: first,
      program: program,
      mint: mint.address,
      lamports: mint.lamports,
      data: mint.data,
      amount: TokenAmount(BigInt.from(2000000)),
      delegatedAmount: TokenAmount(BigInt.zero),
      isAssociated: true,
    );
    return FungibleTokenHolding(
      mintAccount: mint,
      accounts: [
        ata.copyWith(
          address: TokenAccountAddress(address(id + 2)),
          isAssociated: false,
        ),
        ata,
      ],
    );
  }

  FungibleTokenHolding exampleToken() =>
      holding(10, TokenProgram.original, 2).copyWith.mintAccount(
        metadata: TokenMetadata(
          source: TokenMetadataSource.metaplex(
            address: address(14),
            owner: address(15),
          ),
          name: const TokenName('Example token'),
          symbol: const TokenSymbol('EX'),
        ),
      );

  void expectFixedAddress(WidgetTester tester, String label) {
    final section = find.widgetWithText(TransactionWalletAddress, label);
    final value = find.descendant(
      of: section,
      matching: find.text(first.toBase58()),
    );
    final avatar = find.descendant(
      of: section,
      matching: find.byType(AccountAddressAvatar),
    );
    final surface = find
        .descendant(of: section, matching: find.byType(Material))
        .first;
    final theme = Theme.of(tester.element(section));
    expect(tester.widget<AccountAddressAvatar>(avatar).address, first);
    expect(
      tester.widget<Material>(surface).color,
      theme.colorScheme.surfaceContainerLowest,
    );
    expect(
      tester.widget<Material>(surface).borderRadius,
      BorderRadius.circular(16),
    );
    expect(
      find.ancestor(of: value, matching: find.byType(SelectionArea)),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(surface).dy,
      tester.getBottomLeft(find.text(label)).dy + 8,
    );
    expect(tester.getTopLeft(avatar).dx, tester.getTopLeft(surface).dx + 16);
    expect(tester.getTopLeft(value).dx, tester.getTopRight(avatar).dx + 16);
  }

  Future<void> openHistory(
    WidgetTester tester,
    double width, {
    SolBalanceReader? solReader,
    MintAccountReader? mintReader,
    _Holdings? holdings,
    AccountReader? accounts,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = TestWalletAccountRepository();
    for (final address in [first, second]) {
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: address),
      );
    }
    history = _DestinationHistory();
    addTearDown(history.updates.close);
    associatedAddressDeriver = _AssociatedTokenAccountAddressDeriver();
    container = await walletAccountTestContainer(
      accountAddressCurveChecker: _CurveChecker({
        first,
        second,
        address(42),
        address(53),
      }),
      associatedTokenAccountAddressDeriver: associatedAddressDeriver,
      repository: repository,
      destinationHistory: history,
      mintReader: mintReader,
      solReader: solReader == null ? null : (_) => solReader,
      holdingReader: holdings == null ? null : (_) => holdings,
      accountReader: accounts == null ? null : (_) => accounts,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(find.byType(TransactionCreationFab), findsNothing);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Receive'), findsNothing);
  }

  testWidgets(
    'compact History starts a fresh draft for the selected fee payer',
    (tester) async {
      await openHistory(tester, 390);
      final fab = find.byType(TransactionCreationFab);
      expect(tester.getRect(fab).right, 390 - 16);
      expect(
        tester.getRect(fab).bottom,
        tester.getRect(find.byType(NavigationBar)).top - 16,
      );
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final provider = transactionCreationViewModelProvider;
      final draft = container.read(provider).requireValue!;
      expect(draft.feePayer, first);
      expect(draft.instructions, isEmpty);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.widgetWithText(AppBar, 'Create transaction'), findsOneWidget);
      expectFixedAddress(tester, 'Fee payer');
      expect(find.text('Instructions'), findsOneWidget);
      expect(find.text('No instructions'), findsNothing);
      final add = find.ancestor(
        of: find.text('Add instruction'),
        matching: find.bySubtype<OutlinedButton>(),
      );
      final review = find.ancestor(
        of: find.text('Review'),
        matching: find.bySubtype<FilledButton>(),
      );
      expect(tester.widget<OutlinedButton>(add).onPressed, isNotNull);
      expect(tester.widget<FilledButton>(review).onPressed, isNull);
      expect(
        tester.getRect(review).top,
        greaterThan(tester.getRect(add).bottom),
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/transactions');
      expect(container.read(provider.exists), isFalse);
      await container
          .read(currentWalletAccountAddressProvider.notifier)
          .select(second);
      await tester.pumpAndSettle();
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.feePayer, second);
      expect(find.text(second.toBase58()), findsOneWidget);
    },
  );

  testWidgets(
    'the rail opens a root page and resizing preserves its draft',
    (tester) async {
      await openHistory(tester, 600);
      final fab = find.descendant(
        of: find.byType(NavigationRail),
        matching: find.byType(TransactionCreationFab),
      );
      expect(
        tester.getCenter(fab).dx,
        tester.getCenter(find.byType(NavigationRail)).dx,
      );
      await tester.tap(find.byTooltip('Expand navigation'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FloatingActionButton, 'Create transaction'),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(TransactionCreationView)).width, 600);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.widgetWithText(AppBar, 'Review'), findsNothing);
      final draft = container
          .read(transactionCreationViewModelProvider)
          .requireValue;
      for (final width in [
        390.0,
        600.0,
        839.0,
        840.0,
        1200.0,
        1600.0,
        839.0,
        390.0,
      ]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        expect(
          container.read(transactionCreationViewModelProvider).requireValue,
          same(draft),
        );
        final heading = tester.getRect(find.text('Instructions'));
        final add = tester.getRect(find.bySubtype<OutlinedButton>());
        expect(add.left, heading.left);
        expect(add.top, heading.bottom + 8);
        expect(add.width, lessThan(heading.width));
        final review = tester.getRect(find.bySubtype<FilledButton>());
        final payer = tester.getRect(find.text('Fee payer'));
        final config = tester.getRect(find.text('Message config'));
        expect(config.left, payer.left);
        expect(config.top, greaterThan(payer.bottom));
        expect(find.text('Compute unit limit'), findsOneWidget);
        expect(find.text('Priority fee'), findsOneWidget);
        expect(find.text('Heap size'), findsOneWidget);
        expect(find.text('Loaded accounts data size limit'), findsOneWidget);
        expect(find.text('Auto'), findsNWidgets(2));
        expect(find.text('Not set'), findsNWidgets(2));
        final pane = find.ancestor(
          of: find.text('Fee payer'),
          matching: find.byWidgetPredicate((widget) {
            return widget is Material &&
                widget.borderRadius == BorderRadius.circular(16);
          }),
        );
        if (width < 840) {
          expect(pane, findsNothing);
          expect(review.bottom, 844 - (width < 600 ? 16 : 24));
          expect(payer.center.dx, width / 2);
          expect(payer.width, lessThanOrEqualTo(560));
          expect(payer.top, add.bottom + 24);
          expect(payer.left, heading.left);
        } else {
          final surface = tester.getRect(pane);
          final lastTile = tester.getRect(
            find.widgetWithText(ListTile, 'Heap size'),
          );
          expect(
            tester.widget<Material>(pane).color,
            Theme.of(tester.element(pane)).colorScheme.surface,
          );
          expect(surface.width, 360);
          expect(surface.top, heading.top);
          expect(surface.left, heading.right + 24);
          expect(surface.bottom, review.bottom + 16);
          expect(payer.top, surface.top + 16);
          expect(payer.left, surface.left + 16);
          expect(payer.right, surface.right - 16);
          expect(review.top, lastTile.bottom + 24);
          expect(heading.width, lessThanOrEqualTo(720));
          expect((heading.left + surface.right) / 2, width / 2);
        }
        expect(review.height, 56);
        expect(review.width, tester.getSize(find.text('Review')).width + 48);
        expect(review.width, lessThan(add.width));
        expect(review.right, payer.right);
        expect(find.byType(BackButton), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TransactionCreationView), findsNothing);
      expect(find.text('Transaction history'), findsOneWidget);
      await tester.tap(find.text('Trade'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionCreationFab), findsNothing);
    },
  );

  const compute = 'Compute unit limit';
  const data = 'Loaded accounts data size limit';
  const fee = 'Priority fee';
  const heap = 'Heap size';

  Future<void> openConfig(WidgetTester tester, String label) async {
    final tile = find.widgetWithText(ListTile, label);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Dialog, label), findsOneWidget);
    expect(find.widgetWithText(Dialog, 'Cancel'), findsOneWidget);
    expect(find.widgetWithText(Dialog, 'Save'), findsOneWidget);
    final surface = find.descendant(
      of: find.byType(Dialog),
      matching: find.byWidgetPredicate((widget) {
        return widget is Material && widget.type == MaterialType.card;
      }),
    );
    final dialogWidth = tester.getSize(surface).width;
    expect(dialogWidth, lessThan(tester.view.physicalSize.width));
    expect(dialogWidth, lessThanOrEqualTo(560));
  }

  Future<void> tapDialog(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  TransactionDraft draft() {
    return container.read(transactionCreationViewModelProvider).requireValue!;
  }

  for (final width in [390.0, 900.0]) {
    testWidgets('edits and resets one message setting at a time at $width', (
      tester,
    ) async {
      await openHistory(tester, width);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Edit message config'), findsNothing);
      for (final (label, value) in [
        (compute, 'Auto'),
        (data, 'Auto'),
        (fee, 'Not set'),
        (heap, 'Not set'),
      ]) {
        final tile = tester.widget<ListTile>(
          find.widgetWithText(ListTile, label),
        );
        expect(tile.onTap, isNotNull);
        expect(
          find.descendant(
            of: find.byWidget(tile.trailing!),
            matching: find.text(value),
          ),
          findsOneWidget,
        );
      }

      final field = find.byType(TextFormField);
      await openConfig(tester, compute);
      expect(field, findsNothing);
      await tapDialog(tester, 'Fixed');
      await tester.enterText(field, '123456');
      await tapDialog(tester, 'Auto');
      expect(field, findsNothing);
      await tapDialog(tester, 'Fixed');
      expect(find.text('123456'), findsOneWidget);
      expect(draft().config, const TransactionConfigDraft());
      await tapDialog(tester, 'Save');
      expect(find.text('123,456 CU'), findsOneWidget);
      expect(find.text('Auto'), findsOneWidget);

      await openConfig(tester, fee);
      expect(find.text('Fixed'), findsNothing);
      await tester.enterText(field, '1000');
      await tapDialog(tester, 'Save');
      expect(find.text('1,000 lamports'), findsOneWidget);

      await openConfig(tester, heap);
      await tester.enterText(field, '65536');
      await tapDialog(tester, 'Save');
      expect(find.text('65,536 bytes'), findsOneWidget);

      await openConfig(tester, data);
      expect(field, findsNothing);
      await tapDialog(tester, 'Fixed');
      await tester.enterText(field, '67108864');
      await tapDialog(tester, 'Save');
      expect(find.text('67,108,864 bytes'), findsOneWidget);
      final saved = TransactionConfigDraft(
        computeUnitLimit: ComputeUnitLimit.fixed(
          ComputeUnits(BigInt.from(123456)),
        ),
        loadedAccountsDataSizeLimit: LoadedAccountsDataSizeLimit.fixed(
          TransactionByteSize(67108864),
        ),
        priorityFee: Lamports(BigInt.from(1000)),
        heapSize: TransactionByteSize(65536),
      );
      expect(draft().config, saved);

      await openConfig(tester, compute);
      expect(find.text('123456'), findsOneWidget);
      await tapDialog(tester, 'Auto');
      await tapDialog(tester, 'Save');
      expect(
        draft().config,
        saved.copyWith(computeUnitLimit: const ComputeUnitLimit.auto()),
      );
      await openConfig(tester, data);
      expect(find.text('67108864'), findsOneWidget);
      await tapDialog(tester, 'Auto');
      await tapDialog(tester, 'Save');
      for (final label in [fee, heap]) {
        await openConfig(tester, label);
        await tester.tap(find.byTooltip('Clear value'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          isEmpty,
        );
        await tapDialog(tester, 'Save');
      }
      expect(draft().config, const TransactionConfigDraft());
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Transaction history'), findsOneWidget);
    });
  }

  testWidgets('validates only the open setting on Save', (tester) async {
    await openHistory(tester, 900);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    final field = find.byType(TextFormField);
    final errors = find.byWidgetPredicate((widget) {
      return widget is TextField && widget.decoration?.errorText != null;
    });
    for (final (label, invalid, valid) in [
      (compute, ['', '0', '1400001'], '1400000'),
      (data, ['', '0', '67108865'], '1'),
      (heap, ['1024', '32769', '263168'], '32768'),
      (fee, ['-1', '0.5', '18446744073709551616'], '18446744073709551615'),
    ]) {
      final before = draft();
      await openConfig(tester, label);
      if (label == compute || label == data) {
        await tapDialog(tester, 'Fixed');
      }
      for (final value in invalid) {
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
        expect(errors, findsNothing);
        await tapDialog(tester, 'Save');
        expect(errors, findsOneWidget);
        expect(draft(), same(before));
      }
      await tester.enterText(field, valid);
      await tapDialog(tester, 'Save');
      expect(find.byType(Dialog), findsNothing);
    }
    expect(
      draft().config,
      TransactionConfigDraft(
        computeUnitLimit: ComputeUnitLimit.fixed(
          ComputeUnits(BigInt.from(1400000)),
        ),
        loadedAccountsDataSizeLimit: LoadedAccountsDataSizeLimit.fixed(
          TransactionByteSize(1),
        ),
        priorityFee: Lamports(BigInt.parse('18446744073709551615')),
        heapSize: TransactionByteSize(32768),
      ),
    );
    expect(find.text('18,446,744,073,709,551,615 lamports'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
  });

  testWidgets(
    'resizing and discarding a setting preserve previous edits and instructions',
    (tester) async {
      await openHistory(tester, 900);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final instruction = InstructionDraft.transferSol(
        source: first,
        destination: second,
        amount: const TransferSolAmount.max(),
      );
      container
          .read(transactionCreationViewModelProvider.notifier)
          .save(instruction);
      await tester.pumpAndSettle();
      await openConfig(tester, fee);
      await tester.enterText(find.byType(TextFormField), '0');
      await tapDialog(tester, 'Save');
      expect(find.text('0 lamports'), findsOneWidget);
      await openConfig(tester, data);
      await tapDialog(tester, 'Fixed');
      await tester.enterText(find.byType(TextFormField), '1024');
      for (final width in [390.0, 900.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        expect(find.text('1024'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(
          draft().config.loadedAccountsDataSizeLimit,
          const LoadedAccountsDataSizeLimit.auto(),
        );
      }
      await tapDialog(tester, 'Cancel');
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      await openConfig(tester, data);
      expect(find.byType(TextFormField), findsNothing);
      await tapDialog(tester, 'Cancel');
      expect(draft().instructions.single, same(instruction));
      expect(
        draft().config,
        TransactionConfigDraft(priorityFee: Lamports(BigInt.zero)),
      );
    },
  );

  testWidgets(
    'single-pane Review stays at the bottom while instructions scroll',
    (
      tester,
    ) async {
      await openHistory(tester, 390);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(390, 320);
      await tester.pumpAndSettle();

      final review = find.bySubtype<FilledButton>();
      final before = tester.getRect(review);
      final payer = find.text('Fee payer');
      final initialTop = tester.getTopLeft(payer).dy;
      await tester.drag(
        find.byType(ReorderableListView),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(payer).dy, lessThan(initialTop));
      expect(find.text('Message config').hitTestable(), findsOneWidget);
      expect(tester.getRect(review), before);
    },
  );

  testWidgets(
    'Review scrolls with settings independently of instructions across pane changes',
    (tester) async {
      await openHistory(tester, 900);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final provider = transactionCreationViewModelProvider;
      final draft = TransactionDraft(
        feePayer: first,
        instructions: [
          for (var i = 1; i <= 8; i++)
            InstructionDraft.transferSol(
              source: first,
              destination: second,
              amount: TransferSolAmount.fixed(Lamports(BigInt.from(i))),
            ),
        ],
      );
      container.read(provider.notifier).state = AsyncData(draft);
      tester.view.physicalSize = const Size(840, 400);
      await tester.pumpAndSettle();
      final review = find.bySubtype<FilledButton>();
      final initialReview = tester.getRect(review);
      final payer = find.text('Fee payer');
      final initialPayer = tester.getRect(payer);
      final list = find.byType(ReorderableListView);
      final firstTransfer = find.text('0.000000001 SOL');
      expect(
        tester.getRect(firstTransfer).top,
        greaterThan(tester.getRect(find.text('Instructions')).bottom),
      );
      final beforeScroll = tester.getTopLeft(firstTransfer).dy;
      await tester.drag(firstTransfer, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(firstTransfer).dy, lessThan(beforeScroll));
      expect(container.read(provider).requireValue, same(draft));
      expect(tester.getRect(payer), initialPayer);
      expect(tester.getRect(review), initialReview);
      final firstTop = tester.getTopLeft(firstTransfer).dy;
      expect(find.text('Review').hitTestable(), findsNothing);
      await tester.drag(payer, const Offset(0, -400));
      await tester.pumpAndSettle();
      final scrollDistance = initialPayer.top - tester.getTopLeft(payer).dy;
      expect(scrollDistance, isPositive);
      expect(tester.getTopLeft(firstTransfer).dy, firstTop);
      expect(
        tester.getRect(review).top,
        closeTo(initialReview.top - scrollDistance, 0.01),
      );
      expect(find.text('Review').hitTestable(), findsOneWidget);
      expect(tester.getRect(review).bottom, 400 - 24 - 16);

      for (final width in [839.0, 840.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        expect(container.read(provider).requireValue, same(draft));
        if (width < 840) {
          final fixedReview = tester.getRect(review);
          await tester.scrollUntilVisible(
            payer,
            140,
            scrollable: find.descendant(
              of: list,
              matching: find.byType(Scrollable),
            ),
          );
          await tester.pumpAndSettle();
          expect(payer.hitTestable(), findsOneWidget);
          expect(tester.getRect(review), fixedReview);
          final add = tester.getRect(find.bySubtype<OutlinedButton>());
          expect(
            add.top,
            greaterThan(tester.getBottomLeft(find.text('0.000000008 SOL')).dy),
          );
          expect(tester.getTopLeft(payer).dy, add.bottom + 24);
        } else {
          expect(
            tester.getTopLeft(payer).dx,
            greaterThan(tester.getTopRight(list).dx),
          );
        }
      }
    },
  );

  testWidgets('keeps programs beside instruction names and addresses below', (
    tester,
  ) async {
    await openHistory(tester, 390);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    final mint = MintAccountAddress(AccountAddress(Uint8List(32)..last = 3));
    container.read(transactionCreationViewModelProvider.notifier)
      ..save(
        InstructionDraft.transferSol(
          source: first,
          destination: second,
          amount: const TransferSolAmount.max(),
        ),
      )
      ..save(
        InstructionDraft.transferChecked(
          tokenProgram: TokenProgram.original,
          source: TokenAccountAddress(second),
          destination: TokenAccountAddress(first),
          mint: mint,
          authority: first,
          amount: TokenAmount(BigInt.one),
          decimals: TokenDecimals(6),
        ),
      );

    for (final width in [320.0, 390.0, 900.0]) {
      tester.view.physicalSize = Size(width, 844);
      await tester.pumpAndSettle();
      for (final (title, program, source, destination) in [
        ('Transfer SOL', 'System Program', first, second),
        ('Transfer checked', 'Token Program', second, first),
      ]) {
        final tile = find.widgetWithText(ListTile, title);
        final name = tester.getRect(find.text(title));
        final label = tester.getRect(find.text(program));
        expect(label.left, name.right + 8);
        expect(label.center.dy, inInclusiveRange(name.top, name.bottom));
        final from = find.descendant(
          of: tile,
          matching: find.text(source.toBase58()),
        );
        expect(tester.getTopLeft(from).dy, greaterThanOrEqualTo(name.bottom));
        final to = find.descendant(
          of: tile,
          matching: find.text(destination.toBase58()),
        );
        final arrow = find.descendant(
          of: tile,
          matching: find.byIcon(Icons.arrow_forward),
        );
        expect(tester.getSize(from).width, tester.getSize(to).width);
        expect(
          tester.getTopRight(from).dx,
          lessThan(tester.getTopLeft(arrow).dx),
        );
        expect(
          tester.getTopRight(arrow).dx,
          lessThan(tester.getTopLeft(to).dx),
        );
        for (final address in [from, to]) {
          final text = tester.widget<Text>(address);
          expect(text.maxLines, 1);
          expect(text.overflow, TextOverflow.ellipsis);
        }
      }
    }
  });

  for (final width in [390.0, 900.0]) {
    testWidgets('creates and edits associated accounts at $width', (
      tester,
    ) async {
      final mints = {
        for (final program in TokenProgram.values)
          program: MintAccount(
            address: MintAccountAddress(
              AccountAddress(Uint8List(32)..last = 10 + program.index),
            ),
            decimals: TokenDecimals(6),
            program: program,
            lamports: Lamports(BigInt.zero),
            data: AccountData(Uint8List(0)),
            supply: TokenAmount(BigInt.zero),
          ),
      };
      final reader = TestMintAccountReader((addresses) {
        return Stream.value({
          for (final mint in mints.values)
            if (addresses.contains(mint.address)) mint.address: mint,
        });
      });
      await openHistory(tester, width, mintReader: reader);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create idempotent'));
      await tester.pumpAndSettle();
      expect(
        find.byType(AlertDialog),
        width < 600 ? findsNothing : findsOneWidget,
      );
      final fields = find.byType(TextFormField);
      expectFixedAddress(tester, 'Funder');
      expect(fields, findsNWidgets(2));
      expect(find.text('Wallet *'), findsOneWidget);
      expect(find.text('Mint *'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(fields.first).controller!.text,
        isEmpty,
      );
      final provider = transactionCreationViewModelProvider;
      List<InstructionDraft> instructions() {
        return container.read(provider).requireValue!.instructions;
      }

      expect(find.byTooltip('Scan wallet address'), findsOneWidget);
      await tester.tap(
        width < 600 ? find.byTooltip('Close') : find.text('Cancel'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Discard'), findsNothing);
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create idempotent'));
      await tester.pumpAndSettle();
      await tester.enterText(fields.first, 'invalid');
      await tester.enterText(fields.last, second.toBase58());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid wallet address.'), findsOneWidget);
      expect(
        find.text('Enter a valid mint address on this cluster.'),
        findsOneWidget,
      );
      expect(instructions(), isEmpty);
      await tester.enterText(fields.first, second.toBase58());
      await tester.tap(find.byTooltip('Clear mint'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Scan mint address'));
      await tester.pumpAndSettle();
      final original = mints[TokenProgram.original]!.address;
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        BarcodeCapture(
          barcodes: [
            Barcode(
              format: BarcodeFormat.qrCode,
              rawValue: original.value.toBase58(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Token Program'), findsOneWidget);
      expect(find.byType(TokenAvatar), findsNWidgets(2));
      final associated = find.widgetWithText(
        TransactionWalletAddress,
        'Associated token account',
      );
      final originalAddress = tester
          .widget<TransactionWalletAddress>(associated)
          .address;
      expect(originalAddress, isNotNull);
      expect(
        tester
            .widget<TokenAccountAvatar>(find.byType(TokenAccountAvatar))
            .owner,
        second,
      );
      expect(find.byTooltip('Clear mint'), findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      final created = InstructionDraft.createIdempotent(
        funder: first,
        wallet: second,
        mint: original,
        tokenProgram: TokenProgram.original,
      );
      expect(instructions(), [created]);
      expect(find.text('Associated Token Program'), findsOneWidget);
      final tile = find.widgetWithText(ListTile, 'Create idempotent');
      final wallet = find.descendant(
        of: tile,
        matching: find.text(second.toBase58()),
      );
      final mint = find.descendant(
        of: tile,
        matching: find.text(original.value.toBase58()),
      );
      final ata = find.descendant(
        of: tile,
        matching: find.text(originalAddress!.toBase58()),
      );
      final plus = find.descendant(of: tile, matching: find.byIcon(Icons.add));
      final arrow = find.descendant(
        of: tile,
        matching: find.byIcon(Icons.arrow_forward),
      );
      final row = [wallet, plus, mint, arrow, ata];
      for (var i = 1; i < row.length; i++) {
        expect(
          tester.getTopRight(row[i - 1]).dx,
          lessThan(tester.getTopLeft(row[i]).dx),
        );
      }
      for (final address in [wallet, mint, ata]) {
        final text = tester.widget<Text>(address);
        expect(text.maxLines, 1);
        expect(text.overflow, TextOverflow.ellipsis);
        expect(
          tester.getSize(address).width,
          closeTo(tester.getSize(wallet).width, 0.01),
        );
      }
      await tester.tap(find.text('Create idempotent'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.first).controller!.text,
        second.toBase58(),
      );
      expect(
        tester.widget<TextFormField>(fields.last).controller!.text,
        original.value.toBase58(),
      );
      expect(
        tester.widget<TransactionWalletAddress>(associated).address,
        originalAddress,
      );
      final newer = mints[TokenProgram.token2022]!.address;
      await tester.enterText(fields.last, newer.value.toBase58());
      await tester.pumpAndSettle();
      for (final size in [width < 600 ? 900.0 : 390.0, width]) {
        tester.view.physicalSize = Size(size, 844);
        await tester.pumpAndSettle();
        expect(find.text('Token-2022'), findsOneWidget);
        expect(
          tester.widget<TransactionWalletAddress>(associated).address,
          isNot(originalAddress),
        );
        expect(
          tester.widget<TextFormField>(fields.last).controller!.text,
          newer.value.toBase58(),
        );
      }
      final updatedAddress = tester
          .widget<TransactionWalletAddress>(associated)
          .address!;
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(ata, findsNothing);
      expect(
        find.descendant(
          of: tile,
          matching: find.text(updatedAddress.toBase58()),
        ),
        findsOneWidget,
      );
      expect(find.text('Associated Token Program'), findsOneWidget);
      final updated = InstructionDraft.createIdempotent(
        funder: first,
        wallet: second,
        mint: newer,
        tokenProgram: TokenProgram.token2022,
      );
      expect(instructions(), [updated]);
      await tester.tap(find.text('Create idempotent'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Clear mint'));
      await tester.pumpAndSettle();
      expect(associated, findsNothing);
      await tester.tap(
        width < 600 ? find.byTooltip('Close') : find.text('Cancel'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(instructions(), [updated]);
    });

    testWidgets(
      'previews and copies the current associated address at $width',
      (tester) async {
        final mint = exampleToken().mintAccount.copyWith(
          address: MintAccountAddress(
            AccountAddress.fromBase58(
              'So11111111111111111111111111111111111111112',
            ),
          ),
        );
        final reads = <MintAccountAddress>[];
        final reader = TestMintAccountReader((addresses) {
          reads.addAll(addresses);
          return Stream.value({mint.address: mint});
        });
        await openHistory(tester, width, mintReader: reader);
        await tester.tap(find.byTooltip('Create transaction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add instruction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Create idempotent'));
        await tester.pumpAndSettle();

        final fields = find.byType(TextFormField);
        final label = find.text('Associated token account');
        final copy = find.byTooltip('Copy associated token account address');
        const initial = '5os4kc32895qa1smTDGsAVXRiisXRo4UJWauUePnas1u';
        const updated = 'aqxoAhCwpy3oB1BpNw9hL1HdLYLgPpbPjzxDrrQj3Fs';
        final wallet = address(0);
        associatedAddressDeriver.addresses.addAll({
          (first, mint.address, mint.program): TokenAccountAddress(
            AccountAddress.fromBase58(initial),
          ),
          (wallet, mint.address, mint.program): TokenAccountAddress(
            AccountAddress.fromBase58(updated),
          ),
        });
        await tester.enterText(fields.last, mint.address.value.toBase58());
        await tester.pumpAndSettle();
        expect(label, findsNothing);
        await tester.enterText(fields.first, first.toBase58());
        await tester.pumpAndSettle();
        expect(find.text(initial), findsOneWidget);
        expect(
          tester.getTopLeft(label).dy,
          greaterThan(tester.getBottomLeft(fields.last).dy),
        );
        await tester.enterText(fields.first, 'invalid');
        await tester.pumpAndSettle();
        expect(label, findsNothing);
        expect(copy, findsNothing);
        await tester.enterText(
          fields.first,
          wallet.toBase58(),
        );
        await tester.pumpAndSettle();
        expect(find.text(initial), findsNothing);
        expect(find.text(updated), findsOneWidget);
        expect(reads, [mint.address]);
        String? copied;
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            copied = call.arguments['text'] as String;
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await tester.tap(copy);
        await tester.pumpAndSettle();
        expect(copied, updated);
        expect(find.text('Account address copied.'), findsOneWidget);
      },
    );

    testWidgets(
      'suggests recent and owned wallets for Create idempotent at $width',
      (tester) async {
        final mint = exampleToken().mintAccount;
        final reader = TestMintAccountReader((addresses) {
          return Stream.value({mint.address: mint});
        });
        await openHistory(tester, width, mintReader: reader);
        final recent = AccountAddress(Uint8List(32)..first = 100);
        history.entries.addAll([recent, second]);
        await tester.tap(find.byTooltip('Create transaction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add instruction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Create idempotent'));
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        final wallet = fields.first;
        final tiles = find.byType(InstructionWalletTile);
        await tester.enterText(fields.last, mint.address.value.toBase58());
        await tester.pumpAndSettle();
        await tester.tap(wallet);
        await tester.pumpAndSettle();
        expect(history.reads, [(Cluster.mainnet, first)]);
        expect(find.text('Recent'), findsOneWidget);
        expect(find.text('My accounts'), findsOneWidget);
        expect(
          tester
              .widgetList<InstructionWalletTile>(tiles)
              .map((tile) => tile.address),
          [recent, first, second],
        );
        await tester.enterText(wallet, recent.toBase58().substring(0, 6));
        await tester.pumpAndSettle();
        expect(tiles, findsOneWidget);
        await tester.tap(tiles);
        await tester.pumpAndSettle();
        expect(tiles, findsNothing);
        expect(
          tester.widget<TextFormField>(wallet).controller!.text,
          recent.toBase58(),
        );
        await tester.tap(find.byTooltip('Clear wallet'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Scan wallet address'), findsOneWidget);
        expect(
          tester
              .widgetList<InstructionWalletTile>(tiles)
              .map((tile) => tile.address),
          [recent, first, second],
        );
        await tester.tap(tiles.last);
        await tester.pumpAndSettle();
        expect(tiles, findsNothing);
        expect(
          tester.widget<TextFormField>(wallet).controller!.text,
          second.toBase58(),
        );
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(
          container
              .read(transactionCreationViewModelProvider)
              .requireValue!
              .instructions,
          [
            InstructionDraft.createIdempotent(
              funder: first,
              wallet: second,
              mint: mint.address,
              tokenProgram: mint.program,
            ),
          ],
        );
      },
    );

    testWidgets('suggests held mints and accepts other mints at $width', (
      tester,
    ) async {
      final original = exampleToken();
      final token = holding(20, TokenProgram.token2022, 6);
      final frozen = token.copyWith(
        accounts: [
          for (final account in token.accounts) account.copyWith(frozen: true),
        ],
      );
      final external = holding(30, TokenProgram.token2022, 6).mintAccount;
      final holdings = _Holdings([]);
      addTearDown(holdings.changes.close);
      final reads = <MintAccountAddress>[];
      final reader = TestMintAccountReader((addresses) {
        reads.addAll(addresses);
        return Stream.value({
          if (addresses.contains(external.address)) external.address: external,
        });
      });
      await openHistory(tester, width, holdings: holdings, mintReader: reader);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create idempotent'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, second.toBase58());
      await tester.tap(fields.last);
      await tester.pumpAndSettle();
      holdings.changes.add([original, frozen]);
      await tester.pumpAndSettle();
      final firstMint = original.mintAccount.address.value.toBase58();
      final secondMint = frozen.mintAccount.address.value.toBase58();
      expect(find.text(firstMint), findsOneWidget);
      expect(find.text(secondMint), findsOneWidget);
      expect(find.byType(TokenAvatar), findsNWidgets(2));
      for (final query in [
        'ex',
        'AMPLE TOKEN',
        firstMint.substring(firstMint.length - 3),
      ]) {
        await tester.enterText(fields.last, query);
        await tester.pumpAndSettle();
        expect(find.text('EX'), findsOneWidget);
        expect(find.text(secondMint), findsNothing);
      }
      await tester.tap(find.text('EX'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.last).controller!.text,
        firstMint,
      );
      expect(find.text('Token Program'), findsOneWidget);
      expect(find.text('EX'), findsNothing);
      await tester.tap(find.byTooltip('Clear mint'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Scan mint address'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.last).controller!.text,
        secondMint,
      );
      expect(find.text('Token-2022'), findsOneWidget);
      expect(reads, isEmpty);
      await tester.enterText(fields.last, external.address.value.toBase58());
      await tester.pumpAndSettle();
      expect(reads, [external.address]);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        [
          InstructionDraft.createIdempotent(
            funder: first,
            wallet: second,
            mint: external.address,
            tokenProgram: external.program,
          ),
        ],
      );
    });

    testWidgets('cannot add a checked transfer with no holdings at $width', (
      tester,
    ) async {
      await openHistory(tester, width);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer checked'));
      await tester.pumpAndSettle();
      expect(find.text('No eligible token accounts.'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Add'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('resolves owner and planned ATA suggestions at $width', (
      tester,
    ) async {
      final token = exampleToken();
      final mint = token.mintAccount;
      final holdings = _Holdings([token]);
      addTearDown(holdings.changes.close);
      final accounts = _ReviewAccounts(holdings.holdings);
      await openHistory(tester, width, holdings: holdings, accounts: accounts);
      final recent = address(53);
      final ata = TokenAccountAddress(address(50));
      final owned = TokenAccountAddress(address(51));
      associatedAddressDeriver.addresses.addAll({
        (recent, mint.address, mint.program): ata,
        (second, mint.address, mint.program): owned,
      });
      accounts.accounts[owned.value] = Account.data(
        DataAccount.token(
          token.accounts.last.copyWith(address: owned, owner: second),
        ),
      );
      history.entries.addAll([recent, second]);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final provider = transactionCreationViewModelProvider;
      List<InstructionDraft> instructions() {
        return container.read(provider).requireValue!.instructions;
      }

      final fields = find.byType(TextFormField);
      final tiles = find.byType(InstructionWalletTile);
      final preview = find.widgetWithText(
        TransactionWalletAddress,
        'Associated token account',
      );
      Future<void> openTransfer() async {
        await tester.tap(find.text('Add instruction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Transfer checked').hitTestable().last);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byType(DropdownMenuFormField<MintAccountAddress>),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(mint.address.value.toBase58()).hitTestable().last,
        );
        await tester.pumpAndSettle();
        await tester.tap(fields.first);
        await tester.pumpAndSettle();
      }

      Future<void> add() async {
        await tester.enterText(fields.last, '1');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
      }

      await openTransfer();
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('My accounts'), findsOneWidget);
      expect(find.text('Created in this transaction'), findsNothing);
      expect(
        tester
            .widgetList<InstructionWalletTile>(tiles)
            .map((tile) => tile.address),
        [recent, second],
      );
      await tester.tap(tiles.last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TransactionWalletAddress>(preview).address,
        owned.value,
      );
      expect(
        find.textContaining('Create idempotent will be added'),
        findsNothing,
      );
      await tester.tap(find.byTooltip('Clear destination'));
      await tester.pumpAndSettle();
      await tester.tap(tiles.first);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TransactionWalletAddress>(preview).address,
        ata.value,
      );
      expect(
        find.textContaining('Create idempotent will be added'),
        findsOneWidget,
      );
      expect(instructions(), isEmpty);
      await add();
      final creation = InstructionDraft.createIdempotent(
        funder: first,
        wallet: recent,
        mint: mint.address,
        tokenProgram: mint.program,
      );
      final transfer = InstructionDraft.transferChecked(
        source: token.accounts.last.address,
        destination: ata,
        mint: mint.address,
        tokenProgram: mint.program,
        amount: TokenAmount(BigInt.from(100)),
        decimals: mint.decimals,
        authority: first,
      );
      expect(instructions(), [creation, transfer]);
      await openTransfer();
      expect(find.text('Created in this transaction'), findsOneWidget);
      expect(
        tester.widget<InstructionWalletTile>(tiles.first).address,
        ata.value,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.first).controller!.text,
        ata.value.toBase58(),
      );
      await add();
      expect(instructions(), [creation, transfer, transfer]);

      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('Token destinations verified.'), findsOneWidget);
      expect(accounts.batches, [
        {ata.value},
      ]);
      container.read(provider.notifier).reorder(0, 1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Check the destination of instruction #0'),
        findsOneWidget,
      );
      container.read(provider.notifier).remove(1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Check the destination'), findsOneWidget);
    });

    testWidgets('checks unregistered destinations at $width', (tester) async {
      final token = exampleToken();
      final holdings = _Holdings([token]);
      addTearDown(holdings.changes.close);
      await openHistory(
        tester,
        width,
        holdings: holdings,
        accounts: _ReviewAccounts(holdings.holdings),
      );
      history.entries.add(address(43));
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer checked'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byType(DropdownMenuFormField<MintAccountAddress>),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .text(token.mintAccount.address.value.toBase58())
            .hitTestable()
            .last,
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.tap(fields.first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(InstructionWalletTile, address(43).toBase58()),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('This off-curve address'), findsOneWidget);
      expect(find.text('Associated token account'), findsNothing);
      await tester.enterText(fields.last, '1');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        isEmpty,
      );
      await tester.tap(find.byTooltip('Clear destination'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Scan destination address'));
      await tester.pumpAndSettle();
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        BarcodeCapture(
          barcodes: [
            Barcode(
              format: BarcodeFormat.qrCode,
              rawValue: address(44).toBase58(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('This off-curve address'), findsOneWidget);
      expect(associatedAddressDeriver.addresses, isEmpty);
      await tester.enterText(fields.first, address(42).toBase58());
      await tester.pumpAndSettle();
      expect(find.textContaining('Owner account not found'), findsOneWidget);
      expect(find.textContaining('This off-curve address'), findsNothing);
      expect(
        find.textContaining('Create idempotent will be added'),
        findsOneWidget,
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      final saved = container
          .read(transactionCreationViewModelProvider)
          .requireValue!
          .instructions;
      expect(saved, hasLength(2));
      expect(
        (saved.first as CreateIdempotentInstructionDraft).wallet,
        address(42),
      );
      await tester.tap(find.text('Transfer checked'));
      await tester.pumpAndSettle();
      await tester.enterText(fields.last, '2');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        hasLength(2),
      );
    });

    testWidgets('adds and edits checked transfers at $width', (tester) async {
      final original = exampleToken();
      final newer = holding(20, TokenProgram.token2022, 6);
      final holdings = _Holdings([original, newer]);
      addTearDown(holdings.changes.close);
      final accounts = TestChainAccounts(holdings.holdings);
      final recipient = original.accounts.first.copyWith(
        address: TokenAccountAddress(address(13)),
        owner: second,
      );
      accounts.accounts[recipient.address.value] = Account.data(
        DataAccount.token(recipient),
      );
      await openHistory(tester, width, holdings: holdings, accounts: accounts);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer checked'));
      await tester.pumpAndSettle();
      expect(
        find.byType(AlertDialog),
        width < 600 ? findsNothing : findsOneWidget,
      );
      Future<void> selectMint(FungibleTokenHolding token) async {
        await tester.tap(
          find.byType(DropdownMenuFormField<MintAccountAddress>),
        );
        await tester.pumpAndSettle();
        final address = find
            .text(token.mintAccount.address.value.toBase58())
            .hitTestable()
            .last;
        final avatar = find.descendant(
          of: find.ancestor(of: address, matching: find.byType(MenuItemButton)),
          matching: find.byType(TokenAvatar),
        );
        expect(
          tester.getRect(avatar).right,
          lessThan(tester.getRect(address).left),
        );
        await tester.tap(address);
        await tester.pumpAndSettle();
      }

      final fields = find.byType(TextFormField);
      final fieldAvatars = find.byType(TransferFieldAvatar);
      final destinationAvatar = find.descendant(
        of: fields.first,
        matching: find.byType(TokenAccountAvatar),
      );
      expect(fieldAvatars, findsNothing);
      await selectMint(original);
      expect(fieldAvatars, findsNWidgets(2));
      expect(
        tester.widget<TransferFieldAvatar>(fieldAvatars.first).child,
        isA<TokenAvatar>(),
      );
      expect(
        tester
            .widget<TokenAccountAvatar>(
              find.descendant(
                of: fieldAvatars.last,
                matching: find.byType(TokenAccountAvatar),
              ),
            )
            .owner,
        first,
      );
      expect(destinationAvatar, findsNothing);
      expect(find.text('Token Program'), findsOneWidget);
      expect(find.text('Balance: 20,000 EX'), findsOneWidget);
      final scan = find.byTooltip('Scan destination address');
      final clear = find.byTooltip('Clear destination');
      expect(scan, findsOneWidget);
      expect(clear, findsNothing);
      await tester.enterText(fields.first, address(22).toBase58());
      await tester.enterText(fields.last, '1.234');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.textContaining('different, unfrozen'), findsOneWidget);
      expect(destinationAvatar, findsNothing);
      expect(find.textContaining('up to 2 decimal places'), findsOneWidget);

      await tester.enterText(fields.first, recipient.address.value.toBase58());
      await tester.enterText(fields.last, '1.23');
      await tester.pumpAndSettle();
      expect(
        tester.widget<TokenAccountAvatar>(destinationAvatar).owner,
        second,
      );
      expect(fieldAvatars, findsNWidgets(3));
      for (final element in fieldAvatars.evaluate()) {
        final fitted = find
            .descendant(
              of: find.byWidget(element.widget),
              matching: find.byType(FittedBox),
            )
            .first;
        expect(tester.getSize(fitted), const Size.square(24));
      }
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      final expected = InstructionDraft.transferChecked(
        tokenProgram: TokenProgram.original,
        mint: original.mintAccount.address,
        source: original.accounts.last.address,
        destination: recipient.address,
        authority: first,
        decimals: TokenDecimals(2),
        amount: TokenAmount(BigInt.from(123)),
      );
      List<InstructionDraft> instructions() {
        return container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions;
      }

      expect(instructions(), [expected]);
      expect(find.widgetWithText(ListTile, '1.23 EX'), findsOneWidget);
      expect(find.text('Token Program'), findsOneWidget);
      await tester.tap(find.text('Transfer checked'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, '1.23'), findsOneWidget);
      expect(
        tester.widget<TokenAccountAvatar>(destinationAvatar).owner,
        second,
      );
      expect(scan, findsNothing);
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.first).controller!.text,
        isEmpty,
      );
      expect(destinationAvatar, findsNothing);
      expect(scan, findsOneWidget);
      expect(clear, findsNothing);
      expect(find.widgetWithText(TextFormField, '1.23'), findsOneWidget);
      await selectMint(newer);
      expect(destinationAvatar, findsNothing);
      expect(find.text('Token-2022'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '1.23'), findsNothing);
      expect(
        find.widgetWithText(TextFormField, recipient.address.value.toBase58()),
        findsNothing,
      );
      await tester.tap(find.byType(DropdownMenuFormField<TokenAccountAddress>));
      await tester.pumpAndSettle();
      final option = find.text(address(22).toBase58()).hitTestable().last;
      final sourceAvatar = find.descendant(
        of: find.ancestor(of: option, matching: find.byType(MenuItemButton)),
        matching: find.byType(TokenAccountAvatar),
      );
      expect(tester.getSize(sourceAvatar), const Size.square(36));
      expect(
        tester.getRect(sourceAvatar).right,
        lessThan(tester.getRect(option).left),
      );
      await tester.tap(option);
      await tester.pumpAndSettle();
      await tester.enterText(fields.last, '0.000001');
      await tester.tap(scan);
      await tester.pumpAndSettle();
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        BarcodeCapture(
          barcodes: [
            Barcode(
              format: BarcodeFormat.qrCode,
              rawValue: address(21).toBase58(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      for (final size in [width < 600 ? 900.0 : 390.0, width]) {
        tester.view.physicalSize = Size(size, 844);
        await tester.pumpAndSettle();
        expect(clear, findsOneWidget);
        expect(scan, findsNothing);
        expect(
          find.widgetWithText(TextFormField, address(21).toBase58()),
          findsOneWidget,
        );
        expect(find.text('0.000001'), findsOneWidget);
        expect(
          tester.widget<TokenAccountAvatar>(destinationAvatar).owner,
          first,
        );
        expect(find.text('Token-2022'), findsOneWidget);
      }
      holdings.changes.add([
        newer.copyWith(
          accounts: [
            newer.accounts.first.copyWith(amount: TokenAmount(BigInt.one)),
            newer.accounts.last,
          ],
        ),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Balance: 0.000001'), findsOneWidget);
      expect(find.text('0.000001'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(instructions(), [
        InstructionDraft.transferChecked(
          tokenProgram: TokenProgram.token2022,
          mint: newer.mintAccount.address,
          source: newer.accounts.first.address,
          destination: newer.accounts.last.address,
          authority: first,
          decimals: TokenDecimals(6),
          amount: TokenAmount(BigInt.one),
        ),
      ]);
      expect(find.text('Token-2022'), findsOneWidget);
      expect(find.widgetWithText(ListTile, '0.000001'), findsOneWidget);
      expect(find.text('1.23 EX'), findsNothing);
    });

    testWidgets('groups and filters SOL destinations at $width', (
      tester,
    ) async {
      await openHistory(tester, width);
      final recent = AccountAddress(Uint8List(32)..first = 100);
      history.entries.addAll([recent, second, first]);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      final destination = fields.first;
      final tiles = find.byType(InstructionWalletTile);
      final sourceAvatar = find.descendant(
        of: find.widgetWithText(TransactionWalletAddress, 'Source'),
        matching: find.byType(AccountAddressAvatar),
      );
      final destinationAvatar = find.descendant(
        of: destination,
        matching: find.byType(AccountAddressAvatar),
      );
      expect(tester.widget<AccountAddressAvatar>(sourceAvatar).address, first);
      expect(destinationAvatar, findsNothing);
      await tester.enterText(fields.last, '1.25');
      await tester.tap(destination);
      await tester.pumpAndSettle();
      expect(tiles, findsNWidgets(2));
      for (final (tile, address) in [
        (tiles.first, recent),
        (tiles.last, second),
      ]) {
        final avatar = find.descendant(
          of: tile,
          matching: find.byType(AccountAddressAvatar),
        );
        expect(tester.widget<AccountAddressAvatar>(avatar).address, address);
        expect(tester.getSize(avatar), const Size.square(36));
      }
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('My accounts'), findsOneWidget);
      expect(find.text(second.toBase58()), findsOneWidget);
      expect(
        tester.getTopLeft(tiles.first).dy,
        lessThan(tester.getTopLeft(tiles.last).dy),
      );
      await tester.enterText(destination, recent.toBase58().substring(0, 6));
      await tester.pumpAndSettle();
      expect(tiles, findsOneWidget);
      expect(destinationAvatar, findsNothing);
      expect(find.text('My accounts'), findsNothing);
      expect(find.text(recent.toBase58()), findsOneWidget);
      await tester.tap(tiles);
      await tester.pumpAndSettle();
      expect(tiles, findsNothing);
      expect(
        tester.widget<TextFormField>(destination).controller!.text,
        recent.toBase58(),
      );
      expect(find.text('1.25'), findsOneWidget);
      expect(
        tester.widget<AccountAddressAvatar>(destinationAvatar).address,
        recent,
      );
      final icons = find.descendant(
        of: find.byType(TransferFieldAvatar),
        matching: find.byType(FittedBox),
      );
      expect(icons, findsOneWidget);
      expect(tester.getSize(icons), const Size.square(24));
      expect(history.reads, [(Cluster.mainnet, first)]);

      await tester.tap(find.byTooltip('Clear destination'));
      await tester.pumpAndSettle();
      expect(destinationAvatar, findsNothing);
      expect(find.byTooltip('Scan destination address'), findsOneWidget);
      expect(tiles, findsNWidgets(2));
      history.updates.add([]);
      await tester.pumpAndSettle();
      expect(find.text('Recent'), findsNothing);
      expect(tiles, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(destination).controller!.text,
        second.toBase58(),
      );
      expect(find.text('1.25'), findsOneWidget);
      expect(
        tester.widget<AccountAddressAvatar>(destinationAvatar).address,
        second,
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      final draft = container
          .read(transactionCreationViewModelProvider)
          .requireValue!;
      expect(
        (draft.instructions.single as TransferSolInstructionDraft).destination,
        second,
      );
    });

    testWidgets('removes a recent destination without selecting it at $width', (
      tester,
    ) async {
      await openHistory(tester, width);
      final recent = AccountAddress(Uint8List(32)..first = 100);
      history.entries.add(recent);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      final destination = find.byType(TextFormField).first;
      await tester.tap(destination);
      await tester.pumpAndSettle();
      final item = find.text(recent.toBase58());
      if (width < 600) {
        await tester.longPress(item);
      } else {
        await tester.tap(
          item,
          buttons: kSecondaryMouseButton,
          kind: PointerDeviceKind.mouse,
        );
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove from history'));
      await tester.pumpAndSettle();
      expect(history.removals, [(Cluster.mainnet, first, recent)]);
      expect(
        tester.widget<TextFormField>(destination).controller!.text,
        isEmpty,
      );
      await tester.tap(destination);
      await tester.pumpAndSettle();
      expect(item, findsNothing);
      expect(find.text('My accounts'), findsOneWidget);
      await tester.tap(find.byTooltip('Scan destination address'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileScanner), findsOneWidget);
      expect(find.byType(InstructionWalletTile), findsNothing);
    });

    testWidgets('scans only the SOL destination at $width', (tester) async {
      await openHistory(tester, width);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      final destinationAvatar = find.descendant(
        of: fields.first,
        matching: find.byType(AccountAddressAvatar),
      );
      final scan = find.byTooltip('Scan destination address');
      final clear = find.byTooltip('Clear destination');
      final scanner = find.byType(MobileScanner);
      final provider = transactionCreationViewModelProvider;
      void detect(String value) {
        tester.widget<MobileScanner>(scanner).onDetect!(
          BarcodeCapture(
            barcodes: [
              Barcode(format: BarcodeFormat.qrCode, rawValue: value),
            ],
          ),
        );
      }

      await tester.enterText(fields.last, '1.25');
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(scanner, findsOneWidget);
      expect(find.byTooltip('Show my address'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(scan, findsOneWidget);
      expect(find.text('1.25'), findsOneWidget);
      await tester.enterText(fields.first, 'pending');
      await tester.pumpAndSettle();
      expect(scan, findsNothing);
      expect(clear, findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid Solana address.'), findsOneWidget);

      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(find.text('pending'), findsNothing);
      expect(find.text('Enter a valid Solana address.'), findsNothing);
      expect(clear, findsNothing);
      await tester.tap(scan);
      await tester.pumpAndSettle();
      detect('https://example.org');
      await tester.pumpAndSettle();
      expect(find.text('https://example.org'), findsNothing);
      await tester.tap(find.text('Scan again'));
      await tester.pumpAndSettle();
      detect(second.toBase58());
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid Solana address.'), findsNothing);
      expect(find.text(second.toBase58()), findsOneWidget);
      expect(clear, findsOneWidget);
      expect(scan, findsNothing);
      expect(
        tester.widget<AccountAddressAvatar>(destinationAvatar).address,
        second,
      );
      expect(find.text('1.25'), findsOneWidget);
      expect(container.read(provider).requireValue!.instructions, isEmpty);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      final transfer = InstructionDraft.transferSol(
        source: first,
        destination: second,
        amount: TransferSolAmount.fixed(Lamports(BigInt.from(1250000000))),
      );
      expect(container.read(provider).requireValue!.instructions, [transfer]);

      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Max'));
      await tester.pumpAndSettle();
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Clear Max'), findsOneWidget);
      await tester.tap(scan);
      await tester.pumpAndSettle();
      detect(first.toBase58());
      await tester.pumpAndSettle();
      expect(find.byTooltip('Clear Max'), findsOneWidget);
      expect(destinationAvatar, findsNothing);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Choose a different destination for Max.'),
        findsOneWidget,
      );
      expect(container.read(provider).requireValue!.instructions, [transfer]);
    });

    testWidgets('selects, restores and edits Max at $width', (tester) async {
      final sol = _SolReader();
      addTearDown(sol.changes.close);
      await openHistory(tester, width, solReader: sol);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      final max = find.widgetWithText(TextButton, 'Max');
      final clear = find.byTooltip('Clear Max');
      expect(find.text('Balance: 3 SOL'), findsOneWidget);
      final provider = transactionCreationViewModelProvider;
      final expected = InstructionDraft.transferSol(
        source: first,
        destination: second,
        amount: const TransferSolAmount.max(),
      );
      await tester.enterText(fields.first, first.toBase58());
      await tester.enterText(fields.last, '2.5');
      sol.changes.add(Lamports(BigInt.from(1234000000001)));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.widgetWithText(TransactionWalletAddress, 'Source'),
          matching: find.text('Balance: 1,234.000000001 SOL'),
        ),
        findsOneWidget,
      );
      await tester.tap(max);
      await tester.pumpAndSettle();
      sol.changes.add(Lamports(BigInt.zero));
      await tester.pumpAndSettle();
      expect(find.text('Balance: 0 SOL'), findsOneWidget);
      expect(sol.owners, [first]);
      expect(
        tester.widget<TextField>(find.byType(TextField).last).readOnly,
        isTrue,
      );
      expect(
        find.text('The amount will be calculated at review.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(
        find.text('Choose a different destination for Max.'),
        findsOneWidget,
      );
      expect(container.read(provider).requireValue!.instructions, isEmpty);
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(find.text('2.5'), findsOneWidget);
      expect(
        find.text('Choose a different destination for Max.'),
        findsNothing,
      );
      await tester.enterText(fields.first, second.toBase58());
      await tester.enterText(fields.last, '0');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter a positive SOL'), findsOneWidget);
      await tester.tap(max);
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter a positive SOL'), findsNothing);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.instructions, [expected]);
      expect(find.text('Max'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove instruction'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.instructions, isEmpty);
      expect(find.text('Instruction removed'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.instructions, [expected]);
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .widgetWithText(
              width < 600 ? ListTile : MenuItemButton,
              'Transfer SOL',
            )
            .last,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(max).onPressed, isNull);
      expect(find.textContaining('already uses Max'), findsOneWidget);
      await tester.tap(
        width < 600 ? find.byTooltip('Close') : find.text('Cancel'),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      expect(clear, findsOneWidget);
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(max).onPressed, isNotNull);
      await tester.enterText(fields.last, '1');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('1 SOL'), findsOneWidget);
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      await tester.tap(max);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.instructions, [expected]);
    });

    testWidgets(
      'aligns Add instruction headings with the leading icons at $width',
      (tester) async {
        await openHistory(tester, width);
        await tester.tap(find.byTooltip('Create transaction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add instruction'));
        await tester.pumpAndSettle();
        for (final (heading, label) in [
          ('System Program', 'Transfer SOL'),
          ('Token Program / Token-2022', 'Transfer checked'),
          ('Associated Token Program', 'Create idempotent'),
        ]) {
          final item = find.widgetWithText(
            width < 600 ? ListTile : MenuItemButton,
            label,
          );
          final icon = find.descendant(of: item, matching: find.byType(Icon));
          expect(
            tester.getTopLeft(find.text(heading)).dx,
            tester.getTopLeft(icon).dx,
            reason: '$heading should align with the leading icon of $label',
          );
        }
      },
      variant: TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('adds, edits and discards SOL transfers at $width', (
      tester,
    ) async {
      await openHistory(tester, width);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final provider = transactionCreationViewModelProvider;
      List<InstructionDraft> instructions() {
        return container.read(provider).requireValue!.instructions;
      }

      final compact = width < 600;
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), compact ? findsOneWidget : findsNothing);
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(AlertDialog), compact ? findsNothing : findsOneWidget);
      expect(
        find.widgetWithText(AppBar, 'Transfer SOL'),
        compact ? findsOneWidget : findsNothing,
      );
      expect(find.text('Source'), findsOneWidget);
      expect(find.text('Destination *'), findsOneWidget);
      expect(find.text('Amount *'), findsOneWidget);
      final fields = find.byType(TextFormField);
      expectFixedAddress(tester, 'Source');
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.first, '0OIl');
      await tester.enterText(fields.last, '0.0000000001');
      expect(find.text('Enter a valid Solana address.'), findsNothing);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid Solana address.'), findsOneWidget);
      expect(find.textContaining('Enter a positive SOL'), findsOneWidget);
      expect(instructions(), isEmpty);
      await tester.enterText(fields.first, '1' * 44);
      await tester.enterText(fields.last, '0');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid Solana address.'), findsOneWidget);
      expect(find.textContaining('Enter a positive SOL'), findsOneWidget);
      await tester.enterText(fields.first, second.toBase58());
      await tester.enterText(fields.last, '1.000000001');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(instructions(), [
        InstructionDraft.transferSol(
          source: first,
          destination: second,
          amount: TransferSolAmount.fixed(Lamports(BigInt.from(1000000001))),
        ),
      ]);
      expect(find.text('1.000000001 SOL'), findsOneWidget);
      expect(find.text(second.toBase58()), findsOneWidget);
      final add = find.bySubtype<OutlinedButton>();
      final tile = find.widgetWithText(ListTile, 'Transfer SOL');
      final amount = tester.getCenter(find.text('1.000000001 SOL'));
      expect(amount.dy, closeTo(tester.getCenter(tile).dy, 0.01));
      expect(
        amount.dy,
        closeTo(tester.getCenter(find.byIcon(Icons.delete_outline)).dy, 0.01),
      );
      expect(tester.getTopLeft(add).dx, tester.getTopLeft(tile).dx);
      expect(tester.getTopLeft(add).dy, tester.getBottomLeft(tile).dy + 8);
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.first).initialValue,
        second.toBase58(),
      );
      expect(
        tester.widget<TextFormField>(fields.last).initialValue,
        '1.000000001',
      );
      await tester.enterText(fields.last, '2.5');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('2.5 SOL'), findsOneWidget);
      final saved = instructions().single;
      final titleLeft = tester.getTopLeft(find.text('Transfer SOL')).dx;
      await tester.tap(find.text('Transfer SOL'));
      await tester.pumpAndSettle();
      await tester.enterText(fields.last, '3');
      await tester.pumpAndSettle();
      await tester.tap(
        compact ? find.byTooltip('Close') : find.text('Cancel'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(instructions().single, saved);
      expect(find.text('2.5 SOL'), findsOneWidget);
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .widgetWithText(compact ? ListTile : MenuItemButton, 'Transfer SOL')
            .last,
      );
      await tester.pumpAndSettle();
      await tester.enterText(fields.first, second.toBase58());
      await tester.enterText(fields.last, '2.5');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(instructions(), [saved, saved]);
      expect(find.text('2.5 SOL'), findsNWidgets(2));
      expect(tester.getTopLeft(add).dy, tester.getBottomLeft(tile.last).dy + 8);
      await tester.tap(find.text('Transfer SOL').last);
      await tester.pumpAndSettle();
      await tester.enterText(fields.last, '4');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final updated = instructions().last;
      expect(updated, isNot(saved));
      expect(instructions().first, saved);
      expect(find.byIcon(Icons.drag_handle), findsNothing);
      expect(tester.getTopLeft(find.text('Transfer SOL').first).dx, titleLeft);
      final distance =
          tester.getCenter(tile.last).dy - tester.getCenter(tile.first).dy;
      final mouse = await tester.startGesture(
        tester.getCenter(find.text('Transfer SOL').first),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 10; i++) {
        await mouse.moveBy(Offset(0, distance / 10));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await tester.pumpAndSettle();
      await mouse.up();
      await mouse.removePointer();
      await tester.pumpAndSettle();
      expect(instructions(), [updated, saved]);
      expect(find.byType(Dialog), findsNothing);

      final touch = await tester.startGesture(
        tester.getCenter(find.text(second.toBase58()).last),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      for (var i = 0; i < 10; i++) {
        await touch.moveBy(Offset(0, -distance / 10));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await tester.pumpAndSettle();
      await touch.up();
      await tester.pumpAndSettle();
      expect(instructions(), [saved, updated]);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
      final remove = find.byTooltip('Remove instruction');
      expect(remove, findsNWidgets(2));
      expect(find.byIcon(Icons.delete_outline), findsNWidgets(2));
      await tester.tap(remove.first);
      await tester.pumpAndSettle();
      expect(instructions(), [updated]);
      expect(find.byType(Dialog), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(instructions(), [saved, updated]);
      await tester.tap(remove.last);
      await tester.pumpAndSettle();
      expect(instructions(), [saved]);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(instructions(), isEmpty);
      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(instructions(), [saved]);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('expires undo on a new instruction or leaving the draft', (
    tester,
  ) async {
    await openHistory(tester, 390);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    final provider = transactionCreationViewModelProvider;
    final model = container.read(provider.notifier);
    final max = InstructionDraft.transferSol(
      source: first,
      destination: second,
      amount: const TransferSolAmount.max(),
    );
    model.save(max);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove instruction'));
    await tester.pumpAndSettle();
    final undo = tester.widget<SnackBarAction>(find.byType(SnackBarAction));
    model.save(max);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    undo.onPressed();
    expect(container.read(provider).requireValue!.instructions, [max]);

    await tester.tap(find.byTooltip('Remove instruction'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(container.read(provider.exists), isFalse);
  });

  testWidgets('keeps live suggestions reachable above the keyboard', (
    tester,
  ) async {
    await openHistory(tester, 390);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add instruction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer SOL'));
    await tester.pumpAndSettle();
    final destination = find.byType(TextFormField).first;
    await tester.tap(destination);
    await tester.pumpAndSettle();
    expect(find.text('Recent'), findsNothing);
    expect(find.text('My accounts'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 360);
    addTearDown(tester.view.resetViewInsets);
    history.updates.add([
      for (var i = 3; i <= 7; i++) AccountAddress(Uint8List(32)..last = i),
    ]);
    await tester.pumpAndSettle();
    final tiles = find.byType(InstructionWalletTile);
    expect(tiles, findsNWidgets(6));
    expect(tiles.first.hitTestable(), findsOneWidget);
    await tester.drag(tiles.first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tiles.last.hitTestable(), findsOneWidget);
    expect(tester.getBottomLeft(tiles.last).dy, lessThanOrEqualTo(844 - 360));
    await tester.tap(tiles.last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(destination).controller!.text,
      second.toBase58(),
    );
    expect(tiles, findsNothing);
  });

  testWidgets('keeps Max and the manual amount across layout changes', (
    tester,
  ) async {
    await openHistory(tester, 390);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add instruction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer SOL'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).last, '1.25');
    await tester.tap(find.widgetWithText(TextButton, 'Max'));
    await tester.pumpAndSettle();
    for (final width in [900.0, 390.0]) {
      tester.view.physicalSize = Size(width, 844);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Clear Max'), findsOneWidget);
      expect(find.text('1.25'), findsNothing);
    }
    await tester.tap(find.byTooltip('Clear Max'));
    await tester.pumpAndSettle();
    expect(find.text('1.25'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '');
    await tester.tap(find.widgetWithText(TextButton, 'Max'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(
      container
          .read(transactionCreationViewModelProvider)
          .requireValue!
          .instructions,
      isEmpty,
    );
  });

  testWidgets(
    'keeps pending input across resizes and starts each addition empty',
    (tester) async {
      await openHistory(tester, 390);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      for (final amount in ['0.000000001', '2']) {
        await tester.tap(find.text('Add instruction'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, 'Transfer SOL').last);
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextFormField>(fields.first).initialValue,
          isEmpty,
        );
        expect(tester.widget<TextFormField>(fields.last).initialValue, isEmpty);
        await tester.enterText(fields.first, second.toBase58());
        await tester.enterText(fields.last, amount);
        await tester.pumpAndSettle();
        for (final width in [600.0, 839.0, 840.0, 1440.0, 839.0, 390.0]) {
          tester.view.physicalSize = Size(width, 844);
          await tester.pumpAndSettle();
          if (width >= 600) {
            final surface = find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Material && widget.type == MaterialType.card,
              ),
            );
            final dialog = tester.getRect(surface);
            expect(dialog.width, lessThanOrEqualTo(560));
            expect(dialog.center.dx, width / 2);
          } else {
            expect(find.byType(AlertDialog), findsNothing);
          }
          expect(
            tester.widget<TextFormField>(fields.first).initialValue,
            second.toBase58(),
          );
          expect(
            tester.widget<TextFormField>(fields.last).initialValue,
            amount,
          );
        }
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
      }
      final draft = container
          .read(transactionCreationViewModelProvider)
          .requireValue!;
      expect(draft.instructions, hasLength(2));
      expect(find.text('0.000000001 SOL'), findsOneWidget);
      expect(find.text('2 SOL'), findsOneWidget);
    },
  );

  testWidgets('back confirms when the draft contains instructions', (
    tester,
  ) async {
    await openHistory(tester, 390);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    final provider = transactionCreationViewModelProvider;
    final edited = TransactionDraft(
      feePayer: first,
      instructions: [
        InstructionDraft.transferSol(
          source: first,
          destination: second,
          amount: TransferSolAmount.fixed(Lamports(BigInt.one)),
        ),
      ],
    );
    container.read(provider.notifier).state = AsyncData(edited);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(container.read(provider).requireValue, same(edited));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Transaction history'), findsOneWidget);
    expect(container.read(provider.exists), isFalse);
  });
}
