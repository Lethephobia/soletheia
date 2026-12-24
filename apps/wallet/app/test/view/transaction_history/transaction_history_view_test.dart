import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:application/application.dart';
import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart' show RenderParagraph, RenderSliver;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account/account_address_avatar.dart';
import 'package:soletheia/account/account_list_tile.dart';
import 'package:soletheia/account/account_summary_card.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/program/program_avatar.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/token/sol_avatar.dart';
import 'package:soletheia/token/token_account_avatar.dart';
import 'package:soletheia/token/token_avatar.dart';
import 'package:soletheia/token/token_detail_field.dart';
import 'package:soletheia/transaction/transaction_account_tile.dart';
import 'package:soletheia/transaction/transaction_balance_changes.dart';
import 'package:soletheia/view/account_detail.dart';
import 'package:soletheia/view/program_idl_detail.dart';
import 'package:soletheia/view/program_idl_reference.dart';
import 'package:soletheia/view/transaction_detail.dart';
import 'package:soletheia/view/transaction_history.dart';
import 'package:soletheia/view/transaction_instruction_detail.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _TransactionReader implements TransactionReader {
  final signatures = <TransactionSignature>[];
  final requests = <Completer<Transaction?>>[];

  @override
  Stream<Transaction?> watchBySignature(TransactionSignature signature) =>
      fetchBySignature(signature).asStream();

  @override
  Future<Transaction?> fetchBySignature(TransactionSignature signature) {
    signatures.add(signature);
    final request = Completer<Transaction?>();
    requests.add(request);
    return request.future;
  }
}

class _ConfirmationReader implements TransactionConfirmationReader {
  final signatures = <TransactionSignature>[];
  final changes = StreamController<TransactionConfirmation?>();

  @override
  Future<TransactionConfirmation?> fetchBySignature(
    TransactionSignature signature,
  ) {
    throw StateError('History only watches the signature.');
  }

  @override
  Stream<TransactionConfirmation?> watchBySignature(
    TransactionSignature signature,
  ) {
    signatures.add(signature);
    return changes.stream;
  }
}

class _Registry implements TokenRegistry {
  final batches = <Set<MintAccountAddress>>[];

  @override
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  ) async {
    batches.add(mints);
    return {
      for (final mint in mints)
        mint: TokenRegistryEntry(
          name: TokenName(mint.value.bytes.last == 30 ? 'USD Coin' : ''),
          symbol: TokenSymbol(mint.value.bytes.last == 30 ? 'USDC' : 'USDT'),
        ),
    };
  }
}

class _TokenAccounts implements TokenAccountReader {
  final owners = <AccountAddress>[];
  final accounts = <TokenAccount>[];

  @override
  Stream<List<TokenAccount>> watchByOwner(AccountAddress owner) {
    owners.add(owner);
    return Stream.value(accounts);
  }
}

class _Mints implements MintAccountReader {
  final batches = <Set<MintAccountAddress>>[];

  @override
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> addresses,
  ) {
    batches.add(addresses);
    return Stream.value({
      for (final mint in addresses)
        mint: MintAccount(
          address: mint,
          program: TokenProgram.original,
          lamports: Lamports(BigInt.one),
          data: AccountData(Uint8List(0)),
          supply: TokenAmount(BigInt.one),
          decimals: TokenDecimals(2),
        ),
    });
  }
}

class _Accounts extends Fake implements AccountReader {
  final batches = <Set<AccountAddress>>[];

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) {
    batches.add(addresses);
    return Stream.value({for (final address in addresses) address: null});
  }
}

class _IdlReader implements ProgramIdlReader {
  final programs = <AccountAddress>[];
  final documents = StreamController<ProgramIdl?>();

  @override
  Stream<Map<AccountAddress, ProgramIdl?>> watchMany(Set<AccountAddress> keys) {
    programs.addAll(keys);
    return documents.stream.map(
      (value) => {for (final key in keys) key: value},
    );
  }

  @override
  Stream<ProgramIdl?> watch(AccountAddress program) {
    programs.add(program);
    return documents.stream;
  }
}

class _HistoryReader implements TransactionHistoryReader {
  final addresses = <AccountAddress>[];
  final heads = <StreamController<TransactionHistoryWindow>>[];
  final snapshots = <Completer<TransactionHistoryWindow>>[];
  final cursors = <TransactionSignature>[];
  final pages = <Completer<TransactionHistoryWindow>>[];

  @override
  Stream<TransactionHistoryWindow> watchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) {
    expectSync(window, const TransactionHistoryWindowRequest.latest());
    addresses.add(address);
    final head = StreamController<TransactionHistoryWindow>();
    heads.add(head);
    return head.stream;
  }

  @override
  Future<TransactionHistoryWindow> fetchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) {
    if (window is LatestTransactionHistory) {
      expect(window.limit, TransactionHistoryWindowLimit.standard);
      addresses.add(address);
      final snapshot = Completer<TransactionHistoryWindow>();
      snapshots.add(snapshot);
      return snapshot.future;
    }
    expect(address, addresses.last);
    cursors.add((window as OlderTransactionHistory).cursor);
    final page = Completer<TransactionHistoryWindow>();
    pages.add(page);
    return page.future;
  }
}

void main() {
  final first = AccountAddress(Uint8List(32)..last = 1);
  final second = AccountAddress(Uint8List(32)..last = 2);
  late _HistoryReader mainnet;
  late _HistoryReader custom;
  late ProviderContainer container;

  TransactionHistoryEntry entry(int id) {
    return TransactionHistoryEntry(
      signature: TransactionSignature(Uint8List(64)..last = id),
      slot: Slot(id),
      blockTime: id == 1 ? BlockTime.fromUnixSeconds(1000) : null,
      err: id == 1
          ? const TransactionExecutionError.transaction('BlockhashNotFound')
          : null,
      confirmationStatus: TransactionConfirmationStatus.finalized,
      memos: [TransactionMemo('memo $id')],
    );
  }

  TransactionHistoryWindow window(List<int> ids, {bool hasOlder = false}) {
    return TransactionHistoryWindow(
      entries: ids.map(entry).toList(),
      hasOlder: hasOlder,
      hasNewer: false,
    );
  }

  Transaction transaction(
    int id, {
    List<int?> heights = const [2],
    List<TransactionAccountIndex> innerAccounts = const [],
    List<Lamports>? preBalances,
    List<Lamports>? postBalances,
    List<TransactionTokenBalance>? before,
    List<TransactionTokenBalance>? after,
    TransactionConfig? config,
    ComputeUnits? consumed,
    CostUnits? cost,
    List<String>? logs,
    Map<(int, int?), InstructionLogRange> ranges = const {},
    Map<(int, int?), ComputeUnits> instructionUnits = const {},
  }) {
    final call = TransactionInstruction(
      programIdIndex: TransactionAccountIndex(1),
      accounts: [
        TransactionAccountIndex(0),
        TransactionAccountIndex(2),
        TransactionAccountIndex(0),
      ],
      data: InstructionData(Uint8List.fromList([1, 2, 3])),
    );
    return Transaction(
      version: config == null ? TransactionVersion.v0 : TransactionVersion.v1,
      recentBlockhash: Blockhash(Uint8List(32)..last = 9),
      serializedSize: TransactionByteSize(config == null ? 578 : 1420),
      transactionConfig: config,
      slot: entry(id).slot,
      blockTime: entry(id).blockTime,
      signatures: [entry(id).signature],
      accounts: [
        TransactionAccount(
          pubkey: first,
          signer: true,
          writable: true,
          source: TransactionAccountSource.transaction,
        ),
        TransactionAccount(
          pubkey: second,
          signer: false,
          writable: false,
          source: TransactionAccountSource.transaction,
        ),
        TransactionAccount(
          pubkey: AccountAddress(Uint8List(32)..last = 20 + id),
          signer: false,
          writable: true,
          source: config == null
              ? TransactionAccountSource.lookupTable
              : TransactionAccountSource.transaction,
        ),
      ],
      instructions: [call, call],
      meta: TransactionMeta(
        fee: Lamports(BigInt.from(5000)),
        preBalances: preBalances,
        postBalances: postBalances,
        preTokenBalances: before,
        postTokenBalances: after,
        computeUnitsConsumed: consumed,
        costUnits: cost,
        instructionComputeUnits: instructionUnits,
        logMessages: logs,
        instructionLogRanges: ranges,
        err: entry(id).err,
        innerInstructions: [
          TransactionInnerInstructions(
            index: InstructionIndex(0),
            instructions: [
              for (final height in heights)
                TransactionInstruction(
                  programIdIndex: TransactionAccountIndex(1),
                  accounts: innerAccounts,
                  data: InstructionData(Uint8List(0)),
                  stackHeight: height == null
                      ? null
                      : InstructionStackHeight(height),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> openHistory(
    WidgetTester tester, {
    TransactionReader Function(RpcEndpoint)? transactionReader,
    TransactionConfirmationReader? confirmationReader,
    ProgramIdlReader? idlReader,
    AccountReader? accountReader,
    TokenRegistry? registry,
    MintAccountReader? mintReader,
    TokenAccountReader? tokenAccountReader,
  }) async {
    final repo = TestWalletAccountRepository();
    for (final address in [first, second]) {
      await repo.save(const TestUnitOfWork(), WalletAccount(address: address));
    }
    mainnet = _HistoryReader();
    custom = _HistoryReader();
    container = await walletAccountTestContainer(
      repository: repo,
      tokenRegistry: registry,
      mintReader: mintReader,
      tokenAccountReader: tokenAccountReader,
      transactionReader: transactionReader,
      confirmationReader: confirmationReader,
      accountReader: accountReader == null ? null : (_) => accountReader,
      programIdlReader: idlReader == null ? null : (_) => idlReader,
      historyReader: (endpoint) {
        return endpoint == Cluster.mainnet.defaultEndpoint ? mainnet : custom;
      },
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(mainnet.heads, isEmpty);
    await tester.tap(find.text('History'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
  }

  Future<void> pullToRefresh(
    WidgetTester tester, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    await tester.drag(
      find.byType(AccountSummaryCard),
      const Offset(0, 420),
      kind: kind,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
  }

  for (final width in [390.0, 1400.0]) {
    testWidgets('pulls to refresh empty account transactions at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 740);
      addTearDown(tester.view.reset);
      await openHistory(tester);
      mainnet.heads.single.add(window([1]));
      await tester.pumpAndSettle();
      expect(find.byType(RefreshIndicator), findsNothing);
      final router = container.read(routerProvider);
      router.go('/tokens/account/${second.toBase58()}/transactions');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      mainnet.snapshots.single.complete(window([]));
      await tester.pumpAndSettle();
      expect(find.text('No transactions.'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsNothing);
      await tester.pump(const Duration(minutes: 2));
      expect(mainnet.heads, hasLength(1));
      expect(mainnet.snapshots, hasLength(1));

      await pullToRefresh(
        tester,
        kind: width >= 840
            ? PointerDeviceKind.trackpad
            : PointerDeviceKind.touch,
      );
      expect(mainnet.addresses, [first, second, second]);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(find.text('No transactions.'), findsOneWidget);
      mainnet.snapshots.last.complete(window([3, 2]));
      await tester.pumpAndSettle();
      expect(find.text('memo 3'), findsOneWidget);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(mainnet.heads, hasLength(1));
    });

    testWidgets('the account card scrolls with transactions at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 740);
      addTearDown(tester.view.reset);
      await openHistory(tester);
      mainnet.heads.single.add(window([1]));
      await tester.pumpAndSettle();
      final card = find.byType(AccountSummaryCard);
      expect(card, findsNothing);
      final router = container.read(routerProvider);
      router.go('/tokens/account/${second.toBase58()}/transactions');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text(second.toBase58())),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      mainnet.snapshots.single.complete(
        window(List.generate(30, (i) => 30 - i)),
      );
      await tester.pumpAndSettle();
      final title = find.text('Transactions');
      final titleOffset = tester.getTopLeft(title);
      expect(
        tester.getBottomLeft(card).dy,
        lessThan(tester.getTopLeft(find.text('memo 30')).dy),
      );
      await tester.drag(card, const Offset(0, -280));
      await tester.pumpAndSettle();
      expect(card.hitTestable(), findsNothing);
      expect(tester.getTopLeft(title), titleOffset);
      expect(mainnet.addresses, [first, second]);
    });
  }

  testWidgets(
    'refresh retries in place and preserves a detail outside the new page',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1300, 740);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(window([]));
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      router.go('/tokens/account/${second.toBase58()}/transactions');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      mainnet.snapshots.single.complete(window([2], hasOlder: true));
      await tester.pump();
      await tester.pump();
      mainnet.pages.single.complete(window([1]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 1'));
      await tester.pump();
      reader.requests.single.complete(transaction(1));
      await tester.pumpAndSettle();
      final selected = router.state.uri;
      await pullToRefresh(tester);
      mainnet.snapshots.last.completeError(
        TransactionHistoryReadFailed(Exception('offline')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(mainnet.snapshots, hasLength(2));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(find.text('memo 2'), findsOneWidget);
      expect(find.text('BlockhashNotFound'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(mainnet.snapshots, hasLength(3));
      mainnet.snapshots.last.complete(window([4], hasOlder: true));
      await tester.pump();
      await tester.pump();
      expect(mainnet.cursors, [entry(2).signature, entry(4).signature]);
      mainnet.pages.last.complete(window([3]));
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.text('memo 4'), findsOneWidget);
      expect(find.text('memo 3'), findsOneWidget);
      expect(find.text('memo 2'), findsNothing);
      expect(find.text('BlockhashNotFound'), findsOneWidget);
      expect(router.state.uri, selected);
      expect(reader.signatures, [entry(1).signature]);
    },
  );

  testWidgets(
    'leaving account transactions stops a pending refresh retry',
    (tester) async {
      await openHistory(tester);
      mainnet.heads.single.add(window([]));
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      router.go('/tokens/account/${second.toBase58()}/transactions');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      mainnet.snapshots.single.complete(window([2]));
      await tester.pumpAndSettle();
      await pullToRefresh(tester);
      expect(mainnet.snapshots, hasLength(2));
      mainnet.snapshots.last.completeError(
        TransactionHistoryReadFailed(Exception('offline')),
      );
      await tester.pump();
      router.pop();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(AccountSummaryCard), findsNothing);
      expect(mainnet.snapshots, hasLength(2));
    },
  );

  testWidgets('opens linked account collections from NFT transactions', (
    tester,
  ) async {
    await openHistory(tester);
    final router = container.read(routerProvider);
    final path =
        '/tokens/non-fungible/${first.toBase58()}/transactions'
        '/${entry(1).signature.toBase58()}/account/${second.toBase58()}';
    for (final collection in ['tokens', 'transactions']) {
      final uri = Uri.parse('$path/$collection');
      final match = router.configuration.findMatch(uri);
      expect(match.error, isNull);
      expect(match.pathParameters['addressPath'], second.toBase58());
    }
  });

  testWidgets(
    'changes the scoped address when following another account and resizing',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1300, 1560);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(window([1]));
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      final address = transaction(2).accounts.last.pubkey;
      router.go('/tokens/account/${address.toBase58()}/transactions');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(mainnet.addresses.last, address);
      mainnet.snapshots.single.complete(window([2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 2'));
      await tester.pump();
      reader.requests.single.complete(transaction(2));
      await tester.pumpAndSettle();
      for (final width in [839.0, 840.0, 1300.0]) {
        tester.view.physicalSize = Size(width, 1560);
        await tester.pumpAndSettle();
        expect(find.byType(TransactionDetailView), findsOneWidget);
        expect(
          find.byType(TransactionHistoryView),
          width >= 840 ? findsOneWidget : findsNothing,
        );
      }
      expect(mainnet.addresses, [first, address]);
      final transactionUri = router.state.uri;
      await tester.tap(find.text(second.toBase58()));
      await tester.pumpAndSettle();
      final linkedUri = router.state.uri;
      await tester.tap(find.widgetWithText(FilledButton, 'Tokens'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '$linkedUri/tokens');
      expect(find.widgetWithText(Card, second.toBase58()), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri, linkedUri);
      expect(find.text('memo 2'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Transactions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(router.state.uri.path, '$linkedUri/transactions');
      expect(mainnet.addresses, [first, address, second]);
      mainnet.snapshots.last.complete(window([3]));
      await tester.pumpAndSettle();
      expect(find.text('memo 3'), findsOneWidget);
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      expect(find.widgetWithText(Card, second.toBase58()), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AccountDetailView), findsOneWidget);
      expect(router.state.uri, linkedUri);
      expect(find.text(second.toBase58()), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri, transactionUri);
      expect(
        find.widgetWithText(TransactionDetailView, 'memo 2'),
        findsOneWidget,
      );
    },
  );

  for (final width in [390.0, 1400.0]) {
    testWidgets('opens scoped transactions over History at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1700);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(window([2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 2'));
      await tester.pump();
      reader.requests.single.complete(transaction(2));
      await tester.pumpAndSettle();

      final address = transaction(2).accounts.last.pubkey;
      await tester.ensureVisible(find.text(address.toBase58()));
      await tester.tap(find.text(address.toBase58()));
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      final origin = router.state.uri;
      await tester.tap(find.widgetWithText(FilledButton, 'Transactions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(mainnet.addresses, [first, address]);
      mainnet.snapshots.single.complete(window([4, 3], hasOlder: true));
      await tester.pump();
      await tester.pump();
      expect(mainnet.cursors, [entry(3).signature]);
      mainnet.pages.single.complete(window([1]));
      await tester.pumpAndSettle();
      expect(find.text('Transactions'), findsOneWidget);
      expect(find.text(address.toBase58()), findsOneWidget);
      expect(find.byType(FilterChip), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(
        find.byType(DetailPanePlaceholder),
        width >= 840 ? findsOneWidget : findsNothing,
      );
      expect(find.text('memo 2'), findsNothing);
      await tester.tap(find.text('memo 1'));
      await tester.pump();
      expect(reader.signatures, [entry(2).signature, entry(1).signature]);
      reader.requests.last.complete(transaction(1, logs: ['scoped log']));
      await tester.pumpAndSettle();
      expect(find.text('BlockhashNotFound'), findsOneWidget);
      expect(find.text('memo 4'), width >= 840 ? findsOneWidget : findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Logs'));
      await tester.pumpAndSettle();
      expect(find.text('scoped log'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Instruction 0'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionInstructionDetailView), findsOneWidget);
      await tester.tap(find.text('Inner instruction 0.0'));
      await tester.pumpAndSettle();
      expect(find.text('No data.'), findsOneWidget);
      await tester.tap(find.text(second.toBase58()));
      await tester.pumpAndSettle();
      expect(find.byType(AccountDetailView), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('No data.'), findsOneWidget);
      if (width >= 840) {
        await tester.tap(find.text('memo 3'));
        await tester.pump();
        reader.requests.last.complete(transaction(3));
        await tester.pumpAndSettle();
        expect(find.byType(TransactionInstructionDetailView), findsNothing);
        expect(find.byType(TransactionDetailView), findsOneWidget);
      } else {
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Cross-program invocations'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(AppBar, 'Transactions'),
          matching: find.byType(BackButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri, origin);
      expect(find.byType(AccountDetailView), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TransactionDetailView), findsOneWidget);
      expect(mainnet.addresses, [first, address]);
      expect(
        router.state.uri.path,
        '/transactions/${entry(2).signature.toBase58()}',
      );
    });
  }

  testWidgets(
    'shows signed changes on two-line account rows and batches mint lookups',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 1800);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      final registry = _Registry();
      final mints = _Mints();
      await openHistory(
        tester,
        transactionReader: (_) => reader,
        registry: registry,
        mintReader: mints,
      );
      mainnet.heads.single.add(window([2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      TransactionTokenBalance balance(int n) {
        return TransactionTokenBalance(
          accountIndex: TransactionAccountIndex(n),
          owner: n == 1 ? first : second,
          mint: MintAccountAddress(AccountAddress(Uint8List(32)..last = 30)),
          amount: TokenAmount(BigInt.from(123)),
          decimals: TokenDecimals(2),
        );
      }

      final debit = balance(1);
      final credit = balance(2);
      reader.requests.single.complete(
        transaction(
          2,
          before: [debit],
          after: [credit],
          preBalances: [
            1000000000,
            0,
            100,
          ].map((n) => Lamports(BigInt.from(n))).toList(),
          postBalances: [
            899995000,
            100000000,
            100,
          ].map((n) => Lamports(BigInt.from(n))).toList(),
        ),
      );
      await tester.pumpAndSettle();
      final tiles = find.byType(TransactionAccountTile);
      expect(tiles, findsNWidgets(3));
      for (final (index, account) in transaction(2).accounts.indexed) {
        final tile = tiles.at(index);
        final row = tester.widget<ListTile>(
          find.descendant(of: tile, matching: find.byType(ListTile)),
        );
        expect(row.isThreeLine ?? false, isFalse);
        expect(row.leading, isNotNull);
        expect((row.subtitle! as Text).data, account.pubkey.toBase58());
        expect(
          find.descendant(
            of: find.byWidget(row.title!),
            matching: find.textContaining('#$index · '),
          ),
          findsOneWidget,
        );
        final reference = tester.widget<AccountListTile>(
          find.descendant(of: tile, matching: find.byType(AccountListTile)),
        );
        expect(reference.isFirst, index == 0);
        expect(reference.isLast, index == 2);
      }
      expect(find.text('#0 · Fee payer · Signer · Writable'), findsOneWidget);
      expect(findDetailText('0.000005 SOL'), findsOneWidget);
      expect(findDetailText('5,000 lamports'), findsOneWidget);
      expect(find.text('-0.100005 SOL'), findsOneWidget);
      expect(find.text('+0.1 SOL'), findsOneWidget);
      expect(find.text('-1.23 USDC'), findsOneWidget);
      expect(find.text('+1.23 USDC'), findsOneWidget);
      expect(find.text(credit.mint.value.toBase58()), findsNothing);
      for (final width in [320.0, 1600.0]) {
        tester.view.physicalSize = Size(width, 1800);
        await tester.pumpAndSettle();
        final token = tester.getRect(find.text('-1.23 USDC'));
        final sol = tester.getRect(find.text('+0.1 SOL'));
        final changes = find.ancestor(
          of: find.text('-1.23 USDC'),
          matching: find.byType(TransactionBalanceChanges),
        );
        for (final (type, amount) in [(TokenAvatar, token), (SolAvatar, sol)]) {
          final avatar = find.descendant(
            of: changes,
            matching: find.byType(type),
          );
          final bounds = tester.getRect(
            find.ancestor(of: avatar, matching: find.byType(FittedBox)).first,
          );
          expect(bounds.size, const Size.square(16));
          expect(bounds.right + 4, closeTo(amount.left, 0.1));
          expect(bounds.center.dy, closeTo(amount.center.dy, 0.1));
        }
        expect(token.bottom, lessThanOrEqualTo(sol.top));
        expect(token.right, closeTo(sol.right, 0.1));
        expect(tester.takeException(), isNull);
      }
      expect(mints.batches, [
        {credit.mint},
      ]);
      expect(registry.batches, [
        {credit.mint},
      ]);
      expect(reader.requests, hasLength(1));
    },
  );

  testWidgets(
    'splits a reused address without duplicating SOL or instruction accounts',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 1800);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      final mints = _Mints();
      final registry = _Registry();
      await openHistory(
        tester,
        transactionReader: (_) => reader,
        mintReader: mints,
        registry: registry,
      );
      mainnet.heads.single.add(window([2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 2'));
      await tester.pump();

      TransactionTokenBalance balance(int mint) {
        return TransactionTokenBalance(
          accountIndex: TransactionAccountIndex(2),
          owner: first,
          mint: MintAccountAddress(AccountAddress(Uint8List(32)..last = mint)),
          amount: TokenAmount(BigInt.from(123456)),
          decimals: TokenDecimals(2),
        );
      }

      final old = balance(30);
      final current = balance(31);
      final funded = Lamports(BigInt.from(2000000));
      final value = transaction(
        2,
        before: [old],
        after: [current],
        preBalances: [funded, funded, funded],
        postBalances: [funded, funded, Lamports(BigInt.from(2100000))],
      );
      reader.requests.single.complete(value);
      await tester.pumpAndSettle();
      final address = value.accounts.last.pubkey.toBase58();
      final rows = find.widgetWithText(ListTile, address);
      expect(rows, findsNWidgets(2));
      expect(find.text('#2 · Writable · Lookup table'), findsNWidgets(2));
      expect(
        find.descendant(of: rows.first, matching: find.text('Closed account')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: rows.first, matching: find.text('-1,234.56 USDC')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: rows.last, matching: find.text('+1,234.56 USDT')),
        findsOneWidget,
      );
      expect(find.text('+0.0001 SOL'), findsOneWidget);
      expect(
        find.descendant(of: rows.last, matching: find.text('+0.0001 SOL')),
        findsOneWidget,
      );
      expect(tester.widget<ListTile>(rows.first).onTap, isNull);
      expect(tester.widget<ListTile>(rows.last).onTap, isNotNull);
      expect(mints.batches, [
        {old.mint, current.mint},
      ]);
      expect(registry.batches, [
        {old.mint, current.mint},
      ]);
      await tester.tap(find.text('Instruction 0'));
      await tester.pumpAndSettle();
      expect(rows, findsOneWidget);
      expect(find.text('Closed account'), findsNothing);
      expect(tester.widget<ListTile>(rows).trailing, isNull);
    },
  );

  testWidgets('uses only the actual SOL delta for both wrapped SOL mints', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1800);
    addTearDown(tester.view.reset);
    final reader = _TransactionReader();
    final mints = _Mints();
    await openHistory(
      tester,
      transactionReader: (_) => reader,
      mintReader: mints,
    );
    mainnet.heads.single.add(window([2]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 2'));
    await tester.pump();

    TransactionTokenBalance wrapped(int index, int amount) {
      final mint = index == 2
          ? '9pan9bMn5HatX4EJdBwg9VgCa7Uz5HL8N1m5D3NdXejP'
          : 'So11111111111111111111111111111111111111112';
      return TransactionTokenBalance(
        accountIndex: TransactionAccountIndex(index),
        owner: first,
        mint: MintAccountAddress(AccountAddress.fromBase58(mint)),
        amount: TokenAmount(BigInt.from(amount)),
        decimals: TokenDecimals(9),
      );
    }

    final funded = Lamports(BigInt.from(1002039280));
    final zero = Lamports(BigInt.zero);
    reader.requests.single.complete(
      transaction(
        2,
        // SyncNative, a closed account and a newly funded account.
        before: [wrapped(0, 0), wrapped(1, 1000000000)],
        after: [wrapped(0, 1000000000), wrapped(2, 1000000000)],
        preBalances: [funded, funded, zero],
        postBalances: [funded, zero, funded],
      ),
    );
    await tester.pumpAndSettle();
    final tiles = find.byType(TransactionAccountTile);
    expect(tiles, findsNWidgets(3));
    expect(tester.widget<TransactionAccountTile>(tiles.first).trailing, isNull);
    for (final (position, label) in [
      (1, '-1.00203928 SOL'),
      (2, '+1.00203928 SOL'),
    ]) {
      final tile = tester.widget<TransactionAccountTile>(tiles.at(position));
      final trailing = find.byWidget(tile.trailing!);
      expect(
        find.descendant(of: trailing, matching: find.byType(SolAvatar)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trailing, matching: find.byType(TokenAvatar)),
        findsNothing,
      );
      expect(
        find.descendant(of: trailing, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trailing, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(mints.batches, isEmpty);
  });

  testWidgets('labels only accounts closed by this transaction in both lists', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1800);
    addTearDown(tester.view.reset);
    final reader = _TransactionReader();
    final accounts = _Accounts();
    await openHistory(
      tester,
      transactionReader: (_) => reader,
      accountReader: accounts,
    );
    mainnet.heads.single.add(window([2]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final zero = Lamports(BigInt.zero);
    final value = transaction(
      2,
      preBalances: [Lamports(BigInt.from(10000)), zero, Lamports(BigInt.one)],
      postBalances: [Lamports(BigInt.from(5001)), zero, zero],
    );
    reader.requests.single.complete(value);
    await tester.pumpAndSettle();

    void expectClosedAccount() {
      final closed = find.widgetWithText(ListTile, 'Closed account');
      expect(closed, findsOneWidget);
      for (final text in [
        value.accounts.last.pubkey.toBase58(),
        '#2 · Writable · Lookup table',
      ]) {
        expect(
          find.descendant(of: closed, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: find.byType(TransactionAccountTile),
          matching: find.text('Account not found on this cluster.'),
        ),
        findsNWidgets(2),
      );
      expect(accounts.batches, [
        {first, second},
      ]);
    }

    expectClosedAccount();
    await tester.tap(find.text('Instruction 0'));
    await tester.pumpAndSettle();
    expectClosedAccount();
  });

  for (final width in [390.0, 1600.0]) {
    testWidgets('opens transaction, instruction and CPI logs at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1800);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(window([1]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final logsButton = find.widgetWithText(FilledButton, 'Logs');
      expect(logsButton, findsNothing);
      reader.requests.single.complete(
        transaction(
          1,
          logs: const [
            'parent entry',
            'child entry',
            'child exit',
            'parent exit',
            'other output',
            'final output',
          ],
          ranges: const {
            (0, null): InstructionLogRange(start: 0, end: 4),
            (0, 0): InstructionLogRange(start: 1, end: 3),
          },
        ),
      );
      await tester.pumpAndSettle();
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

      Future<void> openLogs(String expectedText) async {
        expect(find.widgetWithIcon(AppBar, Icons.terminal), findsNothing);
        expect(
          find.widgetWithIcon(FilledButton, Icons.terminal),
          findsOneWidget,
        );
        final field = find.byType(TokenDetailField).first;
        expect(tester.getSize(logsButton).height, 48);
        expect(tester.getTopLeft(logsButton).dx, tester.getTopLeft(field).dx);
        expect(
          tester.getBottomLeft(logsButton).dy,
          lessThan(tester.getTopLeft(field).dy),
        );
        await tester.tap(logsButton);
        await tester.pumpAndSettle();
        final title = find.text('Program logs');
        final copy = find.ancestor(
          of: find.byTooltip('Copy logs'),
          matching: find.byType(IconButton),
        );
        final lines = expectedText.split('\n');
        final first = tester.getRect(find.text(lines.first));
        final last = tester.getRect(find.text(lines.last));
        final surface = tester.renderObject<RenderSliver>(
          find.ancestor(
            of: find.text(lines.first),
            matching: find.byType(DecoratedSliver),
          ),
        );
        final button = tester.getRect(copy);
        expect(button.top, first.top);
        expect(
          surface.geometry!.scrollExtent,
          lines.length > 5 ? last.bottom - first.top + 24 : 104,
        );
        final pane = find
            .ancestor(of: title, matching: find.byType(Scaffold))
            .first;
        expect(
          button.right,
          closeTo(tester.getRect(pane).right - 28, 1),
        );
        await tester.tap(copy);
        await tester.pump();
        expect(copied, expectedText);
        expect(find.text('Logs copied.'), findsOneWidget);
        ScaffoldMessenger.of(tester.element(copy)).removeCurrentSnackBar();
        await tester.pumpAndSettle();
      }

      Future<void> back() async {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      await openLogs(
        'parent entry\nchild entry\nchild exit\nparent exit\nother output\nfinal output',
      );
      expect(find.text('parent entry'), findsOneWidget);
      expect(find.text('other output'), findsOneWidget);
      await back();
      await tester.tap(find.text('Instruction 0'));
      await tester.pumpAndSettle();
      await openLogs('parent entry\nchild entry\nchild exit\nparent exit');
      expect(find.text('parent entry'), findsOneWidget);
      expect(find.text('child entry'), findsOneWidget);
      expect(find.text('other output'), findsNothing);
      await back();
      await tester.tap(find.text('Inner instruction 0.0'));
      await tester.pumpAndSettle();
      await openLogs('child entry\nchild exit');
      expect(find.text('child entry'), findsOneWidget);
      expect(find.text('child exit'), findsOneWidget);
      expect(find.text('parent entry'), findsNothing);
      expect(find.text('parent exit'), findsNothing);
      await back();
      expect(find.text('Stack height'), findsOneWidget);
      await back();
      expect(find.text('Cross-program invocations'), findsOneWidget);
      await back();
      await tester.tap(find.text('Instruction 1'));
      await tester.pumpAndSettle();
      expect(logsButton, findsNothing);
      expect(reader.requests, hasLength(1));
    });
  }

  for (final hasUsage in [false, true]) {
    testWidgets('shows v1 resource requests with recorded usage: $hasUsage', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 2200);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(window([1]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      reader.requests.single.complete(
        transaction(
          1,
          config: TransactionConfig(
            priorityFee: Lamports(hasUsage ? BigInt.from(1234) : BigInt.zero),
            computeUnitLimit: ComputeUnits(BigInt.from(200000)),
            loadedAccountsDataSizeLimit: TransactionByteSize(65536),
            heapSize: TransactionByteSize(32768),
          ),
          consumed: hasUsage ? ComputeUnits(BigInt.from(1234)) : null,
          cost: hasUsage ? CostUnits(BigInt.from(9876)) : null,
          instructionUnits: hasUsage
              ? {
                  (0, null): ComputeUnits(BigInt.from(1100)),
                  (0, 0): ComputeUnits(BigInt.from(160)),
                }
              : {},
        ),
      );
      await tester.pumpAndSettle();
      final detail = find.byType(TransactionDetailView);
      final fee = find.widgetWithText(TokenDetailField, 'Fee');
      expect(find.text('Priority fee'), findsNothing);
      expect(
        find.descendant(
          of: fee,
          matching: findDetailText(
            hasUsage
                ? 'Priority fee 1,234 lamports'
                : 'Priority fee 0 lamports',
          ),
        ),
        findsOneWidget,
      );
      final dividers = find.descendant(
        of: detail,
        matching: find.byType(Divider),
      );
      expect(dividers, findsNWidgets(2));
      final rows = [
        find.text('Recent blockhash'),
        find.text('Execution error'),
        find.text('Block time'),
        fee,
        find.text('Memo'),
        dividers.first,
        find.text('Transaction size / limit'),
        find.text(
          hasUsage ? 'Compute units consumed / limit' : 'Compute unit limit',
        ),
        find.text('Heap size'),
        dividers.last,
        find.text('Instructions'),
        find.text('Accounts'),
      ];
      final offsets = rows.map((row) => tester.getTopLeft(row).dy).toList();
      expect(offsets, orderedEquals([...offsets]..sort()));
      expect(findDetailText('1,420 / 4,096 bytes'), findsOneWidget);
      expect(findDetailText('65,536 bytes'), findsOneWidget);
      expect(findDetailText('32,768 bytes'), findsOneWidget);
      expect(
        findDetailText(hasUsage ? '1,234 / 200,000 CU' : '200,000 CU'),
        findsOneWidget,
      );
      expect(findDetailText('1,234 CU'), findsNothing);
      expect(
        findDetailText('9,876 CU'),
        hasUsage ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('Instruction 0'));
      await tester.pumpAndSettle();
      expect(
        find.text('Compute units consumed'),
        hasUsage ? findsOneWidget : findsNothing,
      );
      expect(
        findDetailText('1,100 CU'),
        hasUsage ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('Inner instruction 0.0'));
      await tester.pumpAndSettle();
      expect(
        findDetailText('160 CU'),
        hasUsage ? findsOneWidget : findsNothing,
      );
      expect(findDetailText('1,100 CU'), findsNothing);
    });
  }

  testWidgets(
    'shows ordered calls and account roles, then opens an account in History',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 1640);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      final accounts = _Accounts();
      await openHistory(
        tester,
        accountReader: accounts,
        transactionReader: (endpoint) {
          expect(endpoint, Cluster.mainnet.defaultEndpoint);
          return reader;
        },
      );
      mainnet.heads.single.add(window([2, 1]));
      await tester.pumpAndSettle();
      expect(reader.requests, isEmpty);
      await tester.tap(find.text('memo 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(reader.signatures, [entry(1).signature]);
      expect(find.text('BlockhashNotFound'), findsOneWidget);
      expect(find.byType(DetailProgressIndicator), findsOneWidget);
      reader.requests.single.complete(
        transaction(1, consumed: ComputeUnits(BigInt.from(1234))),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.widgetWithText(TokenDetailField, 'Compute units consumed'),
          matching: findDetailText('1,234 CU'),
        ),
        findsOneWidget,
      );
      expect(find.text('Compute units consumed / limit'), findsNothing);
      expect(find.text('Fee'), findsOneWidget);
      final amount = findDetailText('0.000005 SOL');
      expect(amount, findsOneWidget);
      final colors = Theme.of(tester.element(amount)).colorScheme;
      final span = tester.widget<Text>(amount).textSpan! as TextSpan;
      final unit = span.children!.whereType<TextSpan>().single;
      expect(unit.text?.trim(), 'SOL');
      expect(unit.style?.color, colors.onSurfaceVariant);
      expect(findDetailText('5,000 lamports'), findsOneWidget);
      expect(find.text('Transaction version'), findsNothing);
      expect(find.widgetWithText(AppBar, 'v0'), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Failed · Finalized'), findsOneWidget);
      final failureIcon = find.descendant(
        of: find.widgetWithText(AppBar, 'Failed · Finalized'),
        matching: find.byIcon(Icons.close),
      );
      expect(tester.widget<Icon>(failureIcon).color, colors.error);
      expect(find.text('Status'), findsNothing);
      expect(
        find.descendant(
          of: find.widgetWithText(TokenDetailField, 'Execution error'),
          matching: find.text('BlockhashNotFound'),
        ),
        findsOneWidget,
      );
      expect(find.text('Confirmation status'), findsNothing);
      expect(find.text('Signature (Transaction ID)'), findsOneWidget);
      expect(find.text('Instructions'), findsOneWidget);
      expect(find.text('Accounts'), findsOneWidget);
      final expectedKeys = transaction(1).accounts
          .map((account) => account.pubkey)
          .toSet();
      expect(accounts.batches, [expectedKeys]);
      final outer = find.text('Instruction 0');
      final inner = find.text('Inner instruction 0.0');
      for (final label in [outer, inner]) {
        final row = find.ancestor(of: label, matching: find.byType(ListTile));
        final tile = tester.widget<ListTile>(row);
        expect(tile.leading, isA<ProgramAvatar>());
        expect(
          find.descendant(of: find.byWidget(tile.title!), matching: label),
          findsOneWidget,
        );
        expect(tile.trailing, isNull);
        expect((tile.subtitle! as Text).data, 'Program #1');
      }
      expect(
        tester.getTopLeft(outer).dy,
        lessThan(tester.getTopLeft(inner).dy),
      );
      expect(
        tester.getTopLeft(inner).dy,
        lessThan(tester.getTopLeft(find.text('Instruction 1')).dy),
      );
      expect(find.text('Program #1'), findsNWidgets(3));
      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.text('Data (Base58)'), findsNothing);
      await tester.tap(outer);
      await tester.pumpAndSettle();
      expect(accounts.batches, [expectedKeys]);
      expect(find.text('Account indices'), findsNothing);
      expect(find.text('Program'), findsOneWidget);
      final programRow = find.widgetWithText(ListTile, second.toBase58());
      final programTitle = tester.widget<ListTile>(programRow).title!;
      expect(
        find.descendant(
          of: find.byWidget(programTitle),
          matching: find.text('#1'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widgetList<AccountListTile>(find.byType(AccountListTile))
            .map((tile) => tile.address),
        [second, first, transaction(1).accounts.last.pubkey, first],
      );
      final accountRows = find.descendant(
        of: find.byType(TransactionAccountTile),
        matching: find.byType(ListTile),
      );
      expect(accountRows, findsNWidgets(3));
      for (final (position, index) in [0, 2, 0].indexed) {
        final row = tester.widget<ListTile>(accountRows.at(position));
        expect(row.isThreeLine ?? false, isFalse);
        final address = row.subtitle! as Text;
        expect(address.data, transaction(1).accounts[index].pubkey.toBase58());
        expect(address.maxLines, 1);
        expect(address.overflow, TextOverflow.ellipsis);
        expect(row.trailing, isNull);
        final roles = index == 0
            ? 'Fee payer · Signer · Writable'
            : 'Writable · Lookup table';
        expect(
          find.descendant(
            of: find.byWidget(row.title!),
            matching: find.text('#$index · $roles'),
          ),
          findsOneWidget,
        );
      }
      expect(find.text('Arguments'), findsNothing);
      expect(find.text('Data (Base58)'), findsOneWidget);
      expect(find.text('IDL'), findsNothing);
      expect(find.text('Cross-program invocations'), findsOneWidget);
      await tester.tap(inner);
      await tester.pumpAndSettle();
      expect(find.text('No data.'), findsOneWidget);
      expect(find.text('Cross-program invocations'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Cross-program invocations'), findsOneWidget);
      final instructionAddress = find.descendant(
        of: find.byType(TransactionInstructionDetailView),
        matching: find.text(first.toBase58()),
      );
      await tester.tap(instructionAddress.first);
      await tester.pumpAndSettle();
      expect(find.byType(AccountDetailView), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TransactionInstructionDetailView), findsOneWidget);
      expect(find.text('Ldp'), findsOneWidget);
      expect(find.text(second.toBase58()), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(inner);
      await tester.pumpAndSettle();
      expect(find.text('Stack height'), findsOneWidget);
      expect(find.text('No accounts.'), findsOneWidget);
      expect(find.text('No data.'), findsOneWidget);
      expect(find.text('Ldp'), findsNothing);
      await tester.tap(find.text(second.toBase58()));
      await tester.pumpAndSettle();
      expect(find.byType(AccountDetailView), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Inner instruction 0.0'), findsOneWidget);
      expect(find.text('No data.'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      final payerSubtitle = find.descendant(
        of: find.byType(TransactionDetailView),
        matching: find.text(first.toBase58()),
      );
      final payerRoles = find.text('#0 · Fee payer · Signer · Writable');
      final payerRow = find.ancestor(
        of: payerSubtitle,
        matching: find.byType(ListTile),
      );
      final payerTile = tester.widget<ListTile>(payerRow);
      expect(payerTile.isThreeLine ?? false, isFalse);
      expect(payerTile.leading, isNotNull);
      expect(payerTile.subtitle, tester.widget<Text>(payerSubtitle));
      expect(
        find.descendant(
          of: find.byWidget(payerTile.title!),
          matching: payerRoles,
        ),
        findsOneWidget,
      );
      expect(find.text('#1 · Read-only'), findsOneWidget);
      final address = transaction(1).accounts.last.pubkey.toBase58();
      final lookupSubtitle = find.text(address);
      expect(find.text('#2 · Writable · Lookup table'), findsOneWidget);
      expect(lookupSubtitle, findsOneWidget);
      mainnet.heads.single.add(window([3, 2, 1]));
      await tester.pumpAndSettle();
      expect(reader.requests, hasLength(1));
      await tester.ensureVisible(lookupSubtitle);
      await tester.tap(lookupSubtitle);
      await tester.pumpAndSettle();
      expect(find.byType(AccountDetailView), findsOneWidget);
      expect(
        container.read(routerProvider).state.uri.path,
        '/transactions/${entry(1).signature.toBase58()}/account/$address',
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Instruction 0'), findsOneWidget);
      for (final width in [320.0, 1600.0]) {
        tester.view.physicalSize = Size(width, 1640);
        await tester.pumpAndSettle();
        expect(find.text('Instructions'), findsOneWidget);
        expect(find.text('Accounts'), findsOneWidget);
        final title = tester.widget<ListTile>(payerRow).title!;
        final name = find
            .descendant(of: find.byWidget(title), matching: find.byType(Text))
            .first;
        final subtitle = tester.widget<Text>(payerSubtitle);
        expect(subtitle.maxLines, 1);
        expect(subtitle.overflow, TextOverflow.ellipsis);
        if (width == 320) {
          expect(tester.getTopLeft(payerRoles).dx, tester.getTopLeft(name).dx);
          expect(
            tester.getTopLeft(payerRoles).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(name).dy),
          );
          expect(
            tester.getBottomLeft(payerRoles).dy,
            lessThanOrEqualTo(tester.getTopLeft(payerSubtitle).dy),
          );
          expect(
            tester
                .renderObject<RenderParagraph>(payerSubtitle)
                .didExceedMaxLines,
            isTrue,
          );
        } else {
          expect(
            tester.getTopRight(name).dx,
            lessThan(tester.getTopLeft(payerRoles).dx),
          );
          expect(
            tester.renderObject<RenderParagraph>(payerRoles).didExceedMaxLines,
            isFalse,
          );
        }
        expect(tester.takeException(), isNull);
      }
      expect(reader.requests, hasLength(1));
    },
  );

  testWidgets('shows only direct CPI children and follows nested calls back', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 2400);
    addTearDown(tester.view.reset);
    final reader = _TransactionReader();
    await openHistory(tester, transactionReader: (_) => reader);
    mainnet.heads.single.add(window([2]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    reader.requests.single.complete(
      transaction(
        2,
        heights: [2, 3, 2, 3, 3, 4, 2],
        instructionUnits: {(0, 4): ComputeUnits(BigInt.from(123))},
        logs: const ['earlier call', 'selected call'],
        ranges: const {(0, 4): InstructionLogRange(start: 1, end: 2)},
      ),
    );
    await tester.pumpAndSettle();
    for (final path in [
      '0.0',
      '0.0.0',
      '0.1',
      '0.1.0',
      '0.1.1',
      '0.1.1.0',
      '0.2',
    ]) {
      final row = find.widgetWithText(ListTile, 'Inner instruction $path');
      expect(
        find.descendant(of: row, matching: find.text('#$path')),
        findsOneWidget,
      );
    }
    await tester.tap(find.text('Instruction 0'));
    await tester.pumpAndSettle();
    expect(find.text('Inner instruction 0.2'), findsOneWidget);
    expect(find.text('Inner instruction 0.1.1'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Logs'), findsNothing);
    await tester.tap(find.text('Inner instruction 0.1'));
    await tester.pumpAndSettle();
    expect(find.text('Inner instruction 0.1.0'), findsOneWidget);
    expect(find.text('Inner instruction 0.1.1.0'), findsNothing);
    await tester.tap(find.text('Inner instruction 0.1.1'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(AppBar, 'Inner instruction 0.1.1'),
      findsOneWidget,
    );
    expect(findDetailText('123 CU'), findsOneWidget);
    expect(find.text('Inner instruction 0.1.1.0'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Logs'));
    await tester.pumpAndSettle();
    expect(find.text('selected call'), findsOneWidget);
    expect(find.text('earlier call'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(AppBar, 'Inner instruction 0.1'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Inner instruction 0.2'), findsOneWidget);
    expect(reader.requests, hasLength(1));
  });

  testWidgets('keeps unlabelled stack depths in the outer instruction group', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1640);
    addTearDown(tester.view.reset);
    final reader = _TransactionReader();
    await openHistory(tester, transactionReader: (_) => reader);
    mainnet.heads.single.add(window([2]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    reader.requests.single.complete(transaction(2, heights: [null, null]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Instruction 0'));
    await tester.pumpAndSettle();
    expect(find.text('Inner instruction 0.1'), findsOneWidget);
    await tester.tap(find.text('Inner instruction 0.0'));
    await tester.pumpAndSettle();
    expect(find.text('Cross-program invocations'), findsNothing);
    expect(find.text('Stack height'), findsNothing);
  });

  testWidgets(
    'resolves program and instruction names once and opens the selected call',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 1500);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      final idls = _IdlReader();
      addTearDown(idls.documents.close);
      await openHistory(
        tester,
        transactionReader: (_) => reader,
        idlReader: idls,
      );
      mainnet.heads.single.add(window([2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 2'));
      await tester.pump();
      reader.requests.single.complete(transaction(2));
      await tester.pumpAndSettle();
      expect(find.text('Instruction 0'), findsOneWidget);
      final document = ProgramIdl(
        address: first,
        source: ProgramIdlSource.canonicalPmp,
        authority: null,
        json: const ProgramIdlJson('{}'),
        name: const ProgramName('Example program'),
        types: const [
          ProgramIdlTypeDef(
            name: 'WriteResult',
            docs: ['Result of writing the count.'],
            type: ProgramIdlType.primitive('u8'),
          ),
        ],
        instructions: const [
          ProgramIdlInstruction.anchor(
            name: 'write',
            docs: ['Writes the count.', '', 'The count is unsigned.'],
            discriminator: ProgramIdlDiscriminator([1, 2]),
            returns: ProgramIdlType.defined(name: 'WriteResult'),
            args: [
              ProgramIdlField(
                name: 'count',
                docs: ['Number of items.', '', 'Must be positive.'],
                type: ProgramIdlType.primitive('u8'),
              ),
            ],
          ),
        ],
      );
      idls.documents.add(document);
      await tester.pumpAndSettle();
      expect(find.text('Example program'), findsNWidgets(3));
      expect(find.text('write'), findsNWidgets(2));
      expect(find.text('Inner instruction 0.0'), findsOneWidget);
      for (final (index, name) in [
        ('0', 'write'),
        ('0.0', 'Inner instruction 0.0'),
        ('1', 'write'),
      ]) {
        final tile = tester.widget<ListTile>(
          find.widgetWithText(ListTile, '#$index'),
        );
        expect(
          find.descendant(
            of: find.byWidget(tile.title!),
            matching: find.text(name),
          ),
          findsOneWidget,
        );
        expect((tile.subtitle! as Text).data, 'Example program');
        expect(tile.trailing, isNull);
      }
      await tester.tap(find.text('write').last);
      await tester.pumpAndSettle();
      expect(
        container.read(routerProvider).state.uri.path,
        '/transactions/${entry(2).signature.toBase58()}/instruction/1',
      );
      expect(find.widgetWithText(AppBar, 'write'), findsOneWidget);
      expect(find.text('Arguments'), findsNothing);
      expect(find.text('count · u8'), findsOneWidget);
      final router = container.read(routerProvider);
      final instruction = router.state.uri;
      for (final width in [360.0, 1600.0]) {
        tester.view.physicalSize = Size(width, 1500);
        await tester.pumpAndSettle();
        final list = find.byType(TransactionHistoryView);
        final previousList = width == 1600 ? tester.element(list) : null;
        await tester.tap(find.text('Canonical PMP'));
        await tester.pumpAndSettle();
        final uri = router.state.uri;
        expect(
          uri.path,
          '${instruction.path}/program/${second.toBase58()}/idl/instructions/write',
        );
        expect(find.byType(ProgramIdlReferenceView), findsNothing);
        expect(find.byType(ProgramIdlDetailView), findsOneWidget);
        expect(find.text('Arguments'), findsOneWidget);
        expect(find.text('count'), findsOneWidget);
        expect(find.byTooltip('View JSON'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(ProgramIdlDetailView),
            matching: find.widgetWithIcon(IconButton, Icons.data_object),
          ),
          findsNothing,
        );
        if (previousList != null) {
          expect(tester.element(list), same(previousList));
          expect(
            tester.widget<TransactionHistoryView>(list).selectedSignature,
            entry(2).signature.toBase58(),
          );
          expect(
            tester.getTopRight(list).dx,
            lessThanOrEqualTo(
              tester.getTopLeft(find.byType(ProgramIdlDetailView)).dx,
            ),
          );
        } else {
          expect(list, findsNothing);
        }
        await tester.tap(find.text('WriteResult'));
        await tester.pumpAndSettle();
        expect(find.text('Result of writing the count.'), findsOneWidget);
        expect(router.state.uri.path, uri.path);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri, uri);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri, instruction);
        expect(find.byType(TransactionInstructionDetailView), findsOneWidget);
      }
      expect(find.text('Data (Base58)'), findsNothing);
      final dividers = find.descendant(
        of: find.byType(TransactionInstructionDetailView),
        matching: find.byType(Divider),
      );
      for (final width in [1600.0, 360.0]) {
        tester.view.physicalSize = Size(width, 1500);
        await tester.pumpAndSettle();
        final description = find.text(
          'Writes the count.\n\nThe count is unsigned.',
        );
        expect(description, findsOneWidget);
        expect(
          tester.getBottomLeft(description).dy,
          lessThan(tester.getTopLeft(find.text('Program')).dy),
        );
        expect(dividers, findsNWidgets(2));
        final help = find.bySemanticsLabel('Description for count');
        final docs = find.text('Number of items.\n\nMust be positive.');
        expect(docs, findsNothing);
        await tester.longPress(help);
        await tester.pumpAndSettle();
        expect(docs, findsOneWidget);
        final fields = [
          find.text('IDL'),
          dividers.first,
          find.text('count · u8'),
          find.text('3'),
          dividers.last,
          find.text('Remaining accounts'),
        ];
        for (var i = 1; i < fields.length; i++) {
          expect(
            tester.getBottomLeft(fields[i - 1]).dy,
            lessThanOrEqualTo(tester.getTopLeft(fields[i]).dy),
          );
        }
        expect(find.text('Data (Base58)'), findsNothing);
        expect(find.text('Ldp'), findsNothing);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(docs, findsNothing);
        expect(tester.takeException(), isNull);
      }
      idls.documents.add(
        document.copyWith(
          instructions: const [
            ProgramIdlInstruction.anchor(
              name: 'write',
              discriminator: ProgramIdlDiscriminator([1, 2, 3]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Writes the count.'), findsNothing);
      expect(find.textContaining('Number of items.'), findsNothing);
      expect(find.text('No arguments.'), findsNothing);
      expect(dividers, findsOneWidget);
      expect(find.text('Remaining accounts'), findsOneWidget);
      expect(find.text('Data (Base58)'), findsNothing);
      expect(find.byTooltip('Copy instruction data'), findsNothing);
      // The tag still matches, but this layout leaves a trailing byte.
      idls.documents.add(
        document.copyWith(
          instructions: const [
            ProgramIdlInstruction.anchor(
              name: 'write',
              docs: ['Writes a value.'],
              discriminator: ProgramIdlDiscriminator([1, 2]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Writes a value.'), findsOneWidget);
      expect(dividers, findsOneWidget);
      expect(find.text('IDL'), findsOneWidget);
      expect(find.text('Arguments'), findsNothing);
      expect(find.text('Data (Base58)'), findsOneWidget);
      expect(find.byTooltip('Copy instruction data'), findsOneWidget);
      expect(find.text('Ldp'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('write'), findsNWidgets(2));
      expect(idls.programs, [second]);
      expect(reader.requests, hasLength(1));
    },
  );

  testWidgets(
    'labels repeated accounts by call position and groups CPI extras',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 1600);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      final idls = _IdlReader();
      addTearDown(idls.documents.close);
      await openHistory(
        tester,
        transactionReader: (_) => reader,
        idlReader: idls,
      );
      mainnet.heads.single.add(window([2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 2'));
      await tester.pump();
      final value = transaction(
        2,
        innerAccounts: [
          TransactionAccountIndex(2),
          TransactionAccountIndex(0),
          TransactionAccountIndex(2),
        ],
      );
      reader.requests.single.complete(value);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Instruction 0'));
      await tester.pumpAndSettle();
      expect(find.text('Accounts'), findsOneWidget);
      expect(find.byType(TransactionAccountTile), findsNWidgets(3));
      final dividers = find.descendant(
        of: find.byType(TransactionInstructionDetailView),
        matching: find.byType(Divider),
      );
      expect(dividers, findsOneWidget);
      expect(
        tester.getBottomLeft(find.text('Inner instruction 0.0')).dy,
        lessThan(tester.getTopLeft(dividers).dy),
      );
      expect(
        tester.getBottomLeft(dividers).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text('Accounts')).dy),
      );
      idls.documents.add(
        ProgramIdl(
          address: first,
          source: ProgramIdlSource.canonicalPmp,
          authority: null,
          json: const ProgramIdlJson('{}'),
          accounts: const [
            ProgramIdlAccount.codama(
              name: 'Recipient',
              docs: ['A recipient account.'],
              data: ProgramIdlType.struct([]),
            ),
          ],
          instructions: const [
            ProgramIdlInstruction.anchor(
              name: 'send',
              discriminator: ProgramIdlDiscriminator([1, 2]),
              args: [
                ProgramIdlField(
                  name: 'amount',
                  type: ProgramIdlType.primitive('u8'),
                ),
              ],
              accounts: [
                ProgramIdlInstructionAccount.single(
                  name: 'source',
                  docs: ['Sends the tokens.'],
                ),
                ProgramIdlInstructionAccount.composite(
                  name: 'group',
                  accounts: [
                    ProgramIdlInstructionAccount.single(
                      name: 'destination',
                      docs: ['Destination account.'],
                    ),
                    ProgramIdlInstructionAccount.single(name: 'authority'),
                  ],
                ),
              ],
            ),
            ProgramIdlInstruction.codama(
              name: 'receive',
              discriminators: [ProgramIdlDiscriminatorRule.size(0)],
              accounts: [
                ProgramIdlInstructionAccount.codama(
                  name: 'recipient',
                  accountLink: 'Recipient',
                  docs: ['Receives the tokens.'],
                  isWritable: true,
                  isSigner: ProgramIdlSigner.notRequired,
                ),
              ],
              remainingAccounts: [
                ProgramIdlRemainingAccounts(
                  value: ProgramIdlValue.argument('signers'),
                  docs: ['Additional signers.'],
                ),
              ],
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      void expectRole(
        int position,
        String name,
        int index, [
        String? docs,
      ]) {
        final row = find.byType(TransactionAccountTile).at(position);
        final tile = tester.widget<TransactionAccountTile>(row);
        expect(tile.index.value, index);
        expect(tile.isFirst && tile.isLast, isTrue);
        final heading = find.text(name);
        final help = find.bySemanticsLabel('Description for $name');
        if (docs != null) {
          expect(help, findsOneWidget);
          expect(find.byTooltip(docs), findsOneWidget);
          expect(find.text(docs), findsNothing);
        } else {
          expect(help, findsNothing);
        }
        expect(
          tester.getBottomLeft(heading).dy,
          lessThan(tester.getTopLeft(row).dy),
        );
        if (position > 0) {
          expect(
            tester
                .getBottomLeft(
                  find.byType(TransactionAccountTile).at(position - 1),
                )
                .dy,
            lessThan(tester.getTopLeft(heading).dy),
          );
        }
        expect(
          find.descendant(
            of: row,
            matching: find.text(value.accounts[index].pubkey.toBase58()),
          ),
          findsOneWidget,
        );
      }

      for (final width in [360.0, 1600.0]) {
        tester.view.physicalSize = Size(width, 1600);
        await tester.pumpAndSettle();
        expect(find.text('Accounts'), findsNothing);
        expect(find.text('Remaining accounts'), findsNothing);
        expect(find.text('Data (Base58)'), findsNothing);
        expect(dividers, findsNWidgets(2));
        final idl = find.widgetWithText(TokenDetailField, 'IDL');
        final cpi = find.text('Cross-program invocations');
        expect(tester.getTopLeft(cpi).dy - tester.getBottomLeft(idl).dy, 12);
        final sections = [
          cpi,
          find.text('receive'),
          dividers.first,
          find.text('amount · u8'),
          dividers.last,
          find.text('source'),
        ];
        for (var i = 1; i < sections.length; i++) {
          expect(
            tester.getBottomLeft(sections[i - 1]).dy,
            lessThanOrEqualTo(tester.getTopLeft(sections[i]).dy),
          );
        }
        expectRole(0, 'source', 0, 'Sends the tokens.');
        expectRole(1, 'group.destination', 2, 'Destination account.');
        expectRole(2, 'group.authority', 0);
      }
      await tester.tap(find.text('receive'));
      await tester.pumpAndSettle();
      expectRole(0, 'recipient', 2, 'Receives the tokens.');
      expect(find.text('Remaining accounts'), findsOneWidget);
      expect(find.text('Additional signers.'), findsNothing);
      await tester.longPress(
        find.bySemanticsLabel('Description for Remaining accounts'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Additional signers.'), findsOneWidget);
      final tiles = tester.widgetList<TransactionAccountTile>(
        find.byType(TransactionAccountTile),
      );
      expect(
        tiles.map((tile) => (tile.index.value, tile.isFirst, tile.isLast)),
        [
          (2, true, true),
          (0, true, false),
          (2, false, true),
        ],
      );
      await tester.tap(find.text('Canonical PMP'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Recipient'));
      await tester.pumpAndSettle();
      expect(find.text('A recipient account.'), findsOneWidget);
      expect(find.byType(TransactionHistoryView), findsOneWidget);
      expect(find.byType(ProgramIdlReferenceView), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Account type'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TransactionInstructionDetailView), findsOneWidget);
      expect(idls.programs, [second]);
      expect(reader.requests, hasLength(1));
    },
  );

  testWidgets('shows every signature and the exact fee on a compact screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1500);
    addTearDown(tester.view.reset);
    final reader = _TransactionReader();
    await openHistory(tester, transactionReader: (_) => reader);
    mainnet.heads.single.add(
      window([]).copyWith(
        entries: [
          entry(2).copyWith(
            slot: Slot(345678901),
            transactionIndex: TransactionIndex(1234),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    const position = 'Slot 345,678,901 · #1,234';
    expect(find.widgetWithText(ListTile, position), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text(position)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text('memo 2')).dy),
    );
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    final sample = transaction(2);
    reader.requests.single.complete(
      Transaction(
        version: TransactionVersion.legacy,
        recentBlockhash: sample.recentBlockhash,
        serializedSize: sample.serializedSize,
        slot: Slot(345678901),
        blockTime: BlockTime.fromUnixSeconds(1000),
        signatures: [sample.signature, entry(3).signature],
        accounts: [
          sample.feePayer,
          TransactionAccount(
            pubkey: second,
            signer: true,
            writable: false,
            source: TransactionAccountSource.transaction,
          ),
          sample.accounts.last,
        ],
        instructions: sample.instructions,
        meta: TransactionMeta(
          fee: Lamports(BigInt.one),
          err: null,
          innerInstructions: null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Signature (Transaction ID) · Signer #0'), findsOneWidget);
    expect(find.text('Signature · Signer #1'), findsOneWidget);
    expect(find.text(sample.signature.toBase58()), findsOneWidget);
    expect(find.text(entry(3).signature.toBase58()), findsOneWidget);
    expect(find.byTooltip('Copy signature'), findsNWidgets(2));
    expect(find.byTooltip('Copy recent blockhash'), findsOneWidget);
    expect(find.text(sample.recentBlockhash.toBase58()), findsOneWidget);
    expect(findDetailText('578 / 1,232 bytes'), findsOneWidget);
    expect(findDetailText('32,768 bytes'), findsOneWidget);
    final title = find.text('Transaction');
    final version = find.text('Legacy');
    final status = find.text('Succeeded · Finalized');
    expect(find.widgetWithText(AppBar, 'Legacy'), findsOneWidget);
    expect(
      find.widgetWithText(AppBar, 'Succeeded · Finalized'),
      findsOneWidget,
    );
    expect(find.text('Status'), findsNothing);
    expect(find.text('Execution error'), findsNothing);
    expect(
      tester.getRect(version).left,
      greaterThan(tester.getRect(title).right),
    );
    expect(
      tester.getRect(version).center.dy,
      lessThan(tester.getRect(title).bottom),
    );
    expect(
      tester.getRect(status).top,
      greaterThanOrEqualTo(tester.getRect(title).bottom),
    );
    final check = find.descendant(
      of: find.widgetWithText(AppBar, 'Succeeded · Finalized'),
      matching: find.byIcon(Icons.check),
    );
    expect(tester.getRect(check).left, tester.getRect(title).left);
    expect(tester.getRect(check).right, lessThan(tester.getRect(status).left));
    expect(tester.getCenter(check).dy, tester.getCenter(status).dy);
    expect(
      tester.widget<Icon>(check).color,
      Theme.of(tester.element(title)).colorScheme.primary,
    );
    final textTheme = Theme.of(tester.element(title)).textTheme;
    expect(
      tester.widget<Text>(version).style?.fontSize,
      textTheme.bodyLarge?.fontSize,
    );
    expect(
      DefaultTextStyle.of(tester.element(status)).style.fontSize,
      textTheme.labelMedium?.fontSize,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(TokenDetailField, 'Block time'),
        matching: findDetailText(position),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(TransactionDetailView),
        matching: find.byType(Divider),
      ),
      findsNWidgets(2),
    );
    expect(find.text('Block time'), findsOneWidget);
    expect(findDetailText('0.000000001 SOL'), findsOneWidget);
    expect(findDetailText('1 lamport'), findsOneWidget);
    expect(find.text('Inner instructions are unavailable.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'keeps the slot, error and requested fee without execution metadata',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 950);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(
        window([]).copyWith(
          entries: [
            entry(2).copyWith(
              confirmationStatus: null,
              transactionIndex: TransactionIndex(0),
              err: TransactionExecutionError.instruction(
                instructionIndex: InstructionIndex(1),
                kind: 'Custom',
                customCode: CustomProgramErrorCode(6001),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Slot 2 · #0'), findsOneWidget);
      await tester.tap(find.text('memo 2'));
      await tester.pump();
      final sample = transaction(2);
      reader.requests.single.complete(
        Transaction(
          version: TransactionVersion.v1,
          recentBlockhash: sample.recentBlockhash,
          serializedSize: sample.serializedSize,
          slot: sample.slot,
          blockTime: null,
          signatures: sample.signatures,
          accounts: sample.accounts,
          instructions: sample.instructions,
          transactionConfig: TransactionConfig(
            priorityFee: Lamports(BigInt.one),
          ),
          meta: null,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'v1'), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
      expect(
        findDetailText('Instruction #1 · Custom program error 6001'),
        findsOneWidget,
      );
      expect(find.text('Block time'), findsNothing);
      final slot = find.widgetWithText(TokenDetailField, 'Slot');
      expect(
        find.descendant(of: slot, matching: find.text('2')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: slot, matching: findDetailText('#0')),
        findsOneWidget,
      );
      expect(find.text('Fee'), findsNothing);
      expect(find.text('Priority fee'), findsOneWidget);
      expect(findDetailText('1 lamport'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('distinguishes missing execution metadata from a zero fee', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1500);
    addTearDown(tester.view.reset);
    final reader = _TransactionReader();
    await openHistory(tester, transactionReader: (_) => reader);
    mainnet.heads.single.add(window([2, 1]));
    await tester.pumpAndSettle();
    for (final id in [1, 2]) {
      await tester.tap(find.text('memo $id'));
      await tester.pump();
      final sample = transaction(id);
      reader.requests.last.complete(
        Transaction(
          version: TransactionVersion.v1,
          recentBlockhash: sample.recentBlockhash,
          serializedSize: sample.serializedSize,
          slot: sample.slot,
          blockTime: null,
          signatures: sample.signatures,
          accounts: sample.accounts,
          instructions: sample.instructions,
          meta: id == 1
              ? null
              : TransactionMeta(
                  fee: Lamports(BigInt.zero),
                  err: null,
                  innerInstructions: const [],
                ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('v1'), findsOneWidget);
      expect(find.text('Instruction 0'), findsOneWidget);
      if (id == 1) {
        expect(find.text('Fee'), findsNothing);
        expect(find.text('BlockhashNotFound'), findsOneWidget);
        expect(find.text('Block time'), findsOneWidget);
      } else {
        expect(findDetailText('0 SOL'), findsOneWidget);
        expect(findDetailText('0 lamports'), findsOneWidget);
        expect(find.text('Inner instructions are unavailable.'), findsNothing);
      }
    }
  });

  testWidgets('creating a transaction preserves the selected history detail', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final reader = _TransactionReader();
    await openHistory(tester, transactionReader: (_) => reader);
    mainnet.heads.single.add(window(List.generate(28, (index) => 28 - index)));
    await tester.pumpAndSettle();
    final scroll = find.descendant(
      of: find.byType(TransactionHistoryView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('memo 2'),
      250,
      scrollable: scroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    reader.requests.single.complete(transaction(2));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(scroll).position.pixels;
    expect(offset, greaterThan(0));
    final detail = tester.element(find.byType(TransactionDetailView));
    final router = container.read(routerProvider);
    final location = router.state.uri;
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Add instruction'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(router.state.uri, location);
    expect(tester.element(find.byType(TransactionDetailView)), same(detail));
    expect(tester.state<ScrollableState>(scroll).position.pixels, offset);
    expect(reader.requests, hasLength(1));
  });

  testWidgets(
    'history shows slots and detail colors execution and confirmation',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1400, 900);
      addTearDown(tester.view.reset);
      await openHistory(tester);
      mainnet.heads.single.add(
        window([]).copyWith(
          entries: [
            entry(4).copyWith(confirmationStatus: null),
            entry(3).copyWith(
              confirmationStatus: TransactionConfirmationStatus.processed,
            ),
            entry(2),
            entry(1),
          ],
        ),
      );
      await tester.pumpAndSettle();
      for (final id in [4, 3, 2, 1]) {
        final row = find.widgetWithText(ListTile, 'memo $id');
        expect(
          find.descendant(of: row, matching: find.text('Slot $id')),
          findsOneWidget,
        );
        final icon = tester.widget<ListTile>(row).leading! as Icon;
        expect(icon.semanticLabel, id == 1 ? 'Failed' : 'Succeeded');
      }
      expect(find.textContaining('Succeeded'), findsNothing);
      expect(find.textContaining('Failed'), findsNothing);
      await tester.tap(find.text('memo 4'));
      await tester.pumpAndSettle();
      final outcome = find.text('Succeeded');
      final colors = Theme.of(tester.element(outcome)).colorScheme;
      expect(tester.widget<Text>(outcome).style?.color, colors.primary);
      for (final (id, label, result, confirmation) in [
        (3, 'Succeeded · Processed', colors.primary, colors.onSurfaceVariant),
        (2, 'Succeeded · Finalized', colors.primary, colors.tertiary),
        (1, 'Failed · Finalized', colors.error, colors.tertiary),
      ]) {
        await tester.tap(find.widgetWithText(ListTile, 'memo $id'));
        await tester.pumpAndSettle();
        final text = tester.widget<Text>(find.text(label));
        final spans = (text.textSpan! as TextSpan).children!;
        expect(spans.map((span) => span.style?.color ?? text.style?.color), [
          result,
          colors.onSurfaceVariant,
          confirmation,
        ]);
      }
    },
  );

  testWidgets('updates confirmation without refreshing history or the body', (
    tester,
  ) async {
    final reader = _TransactionReader();
    final confirmations = _ConfirmationReader();
    await openHistory(
      tester,
      transactionReader: (_) => reader,
      confirmationReader: confirmations,
    );
    final confirmed = entry(2).copyWith(
      confirmationStatus: TransactionConfirmationStatus.confirmed,
    );
    mainnet.heads.single.add(window([]).copyWith(entries: [confirmed]));
    await tester.pumpAndSettle();
    expect(confirmations.signatures, isEmpty);
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    reader.requests.single.complete(transaction(2));
    await tester.pumpAndSettle();
    expect(confirmations.signatures, [confirmed.signature]);
    final appBar = find.descendant(
      of: find.byType(TransactionDetailView),
      matching: find.byType(AppBar),
    );
    final status = find.descendant(
      of: appBar,
      matching: find.text('Succeeded · Confirmed'),
    );
    expect(status, findsOneWidget);
    final colors = Theme.of(tester.element(status)).colorScheme;
    final confirmedLabel = tester.widget<Text>(status);
    final spans = (confirmedLabel.textSpan! as TextSpan).children!;
    expect(spans.first.style?.color, colors.primary);
    expect(
      spans.last.style?.color ?? confirmedLabel.style?.color,
      colors.onSurfaceVariant,
    );
    confirmations.changes.add(null);
    await tester.pump();
    expect(status, findsOneWidget);
    confirmations.changes.add(
      const TransactionConfirmation(
        slot: null,
        confirmationStatus: TransactionConfirmationStatus.finalized,
        err: null,
      ),
    );
    await tester.pumpAndSettle();
    final finalized = find.descendant(
      of: appBar,
      matching: find.text('Succeeded · Finalized'),
    );
    final finalizedSpan = tester.widget<Text>(finalized).textSpan! as TextSpan;
    expect(finalizedSpan.children!.last.style?.color, colors.tertiary);
    expect(reader.requests, hasLength(1));
    expect(find.byType(DetailProgressIndicator), findsNothing);
    mainnet.heads.single.add(window([2]));
    await tester.pumpAndSettle();
    expect(confirmations.changes.hasListener, isFalse);
    expect(reader.requests, hasLength(1));
    unawaited(confirmations.changes.close());
  });

  testWidgets('leaving an unfinalized detail cancels its status watch', (
    tester,
  ) async {
    final reader = _TransactionReader();
    final confirmations = _ConfirmationReader();
    await openHistory(
      tester,
      transactionReader: (_) => reader,
      confirmationReader: confirmations,
    );
    mainnet.heads.single.add(
      window([]).copyWith(
        entries: [
          entry(2).copyWith(
            confirmationStatus: TransactionConfirmationStatus.confirmed,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    reader.requests.single.complete(transaction(2));
    await tester.pumpAndSettle();
    expect(confirmations.changes.hasListener, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(confirmations.changes.hasListener, isFalse);
  });

  testWidgets('skips confirmation for a finalized history entry', (
    tester,
  ) async {
    final reader = _TransactionReader();
    final confirmations = _ConfirmationReader();
    await openHistory(
      tester,
      transactionReader: (_) => reader,
      confirmationReader: confirmations,
    );
    mainnet.heads.single.add(window([2]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    reader.requests.single.complete(transaction(2));
    await tester.pumpAndSettle();
    expect(confirmations.signatures, isEmpty);
    expect(reader.requests, hasLength(1));
  });

  testWidgets(
    'retries network errors without hiding the summary and stops on unsupported versions',
    (tester) async {
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(window([2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 2'));
      await tester.pump();
      reader.requests.single.completeError(
        TransactionReadFailed(Exception('offline')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Signature (Transaction ID)'), findsOneWidget);
      expect(find.byType(DetailProgressIndicator), findsOneWidget);
      expect(reader.requests, hasLength(1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(reader.requests, hasLength(2));
      reader.requests.last.completeError(const UnsupportedTransactionVersion());
      await tester.pumpAndSettle();
      expect(
        find.text('This transaction version is not supported.'),
        findsOneWidget,
      );
      expect(find.byType(DetailProgressIndicator), findsNothing);
      await tester.pump(const Duration(seconds: 10));
      expect(reader.requests, hasLength(2));
    },
  );

  testWidgets('ignores stale responses across signatures and RPC endpoints', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1200);
    addTearDown(tester.view.reset);
    final oldReader = _TransactionReader();
    final newReader = _TransactionReader();
    await openHistory(
      tester,
      transactionReader: (endpoint) {
        return endpoint == Cluster.mainnet.defaultEndpoint
            ? oldReader
            : newReader;
      },
    );
    mainnet.heads.single.add(window([2, 1]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('memo 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('memo 2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(oldReader.signatures, [entry(1).signature, entry(2).signature]);
    oldReader.requests.first.complete(transaction(1));
    await tester.pump();
    expect(find.text('Instructions'), findsNothing);
    await container
        .read(networkRepositoryProvider)
        .saveEndpoint(
          Cluster.mainnet,
          RpcEndpoint(Uri.https('other.test', '/rpc')),
        );
    await tester.pump();
    await tester.pump();
    custom.heads.single.add(window([2]));
    await tester.pump();
    await tester.pump();
    expect(newReader.signatures, [entry(2).signature]);
    newReader.requests.single.complete(null);
    oldReader.requests.last.complete(transaction(2));
    await tester.pumpAndSettle();
    expect(
      find.text('Transaction details are unavailable.'),
      findsOneWidget,
    );
    expect(find.text('Instructions'), findsNothing);
    expect(find.text('Signature (Transaction ID)'), findsOneWidget);
  });

  testWidgets(
    'shows a one-line memo preview and preserves the full memo in detail',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 740);
      addTearDown(tester.view.reset);
      await openHistory(tester);
      const memo =
          'Payment\r\nfor December\nincluding all outstanding invoices and delivery fees.';
      final transaction = entry(2)
          .copyWith(memos: const [TransactionMemo(memo)]);
      mainnet.heads.single.add(window([]).copyWith(entries: [transaction]));
      await tester.pumpAndSettle();

      final preview = find.text(
        'Payment for December including all outstanding invoices and delivery fees.',
      );
      final text = tester.widget<Text>(preview);
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(
        tester.renderObject<RenderParagraph>(preview).didExceedMaxLines,
        isTrue,
      );
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(find.text('Memo'), findsOneWidget);
      expect(find.text(memo), findsOneWidget);
      expect(tester.widget<Text>(find.text(memo)).maxLines, isNull);
    },
  );

  testWidgets('previews multiple memos on one line and shows each in detail', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 740);
    addTearDown(tester.view.reset);
    await openHistory(tester);
    final transaction = entry(2).copyWith(
      memos: const [
        TransactionMemo('支払い; 済'),
        TransactionMemo(''),
        TransactionMemo('Receipt\n🧾'),
      ],
    );
    mainnet.heads.single.add(window([]).copyWith(entries: [transaction]));
    await tester.pumpAndSettle();
    final preview = find.text('支払い; 済 · Receipt 🧾');
    expect(tester.widget<Text>(preview).maxLines, 1);
    await tester.tap(preview);
    await tester.pumpAndSettle();
    expect(find.text('Memos'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('支払い; 済')).dy,
      lessThan(tester.getTopLeft(find.text('Receipt\n🧾')).dy),
    );
  });

  testWidgets('updates trailing time without reloading history', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.reset);
    await openHistory(tester);
    final time = clock.now().subtract(const Duration(seconds: 58));
    final recent =
        entry(
          3,
        ).copyWith(
          blockTime: BlockTime(time),
          slot: Slot(345678901),
          memos: const [],
        );
    final signature = recent.signature.toBase58();
    mainnet.heads.single.add(
      window([]).copyWith(
        entries: [
          recent,
          entry(2).copyWith(confirmationStatus: null),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final row = find.widgetWithText(ListTile, signature);
    final tile = tester.widget<ListTile>(row);
    final colors = Theme.of(tester.element(row)).colorScheme;
    final check = tile.leading! as Icon;
    expect(check.icon, Icons.check);
    expect(check.color, colors.primary);
    expect(tester.getSize(find.byWidget(check)), const Size.square(24));
    expect(tile.trailing, isNotNull);
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'memo 2')).trailing,
      isNull,
    );
    expect(find.text('Slot 2'), findsOneWidget);
    expect(find.byTooltip(signature), findsNothing);
    final title = tester.widget<Text>(find.text(signature));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    final trailing = find.byWidget(tile.trailing!);
    expect(
      find.descendant(of: trailing, matching: find.text('Just now')),
      findsOneWidget,
    );
    expect(
      tester.getRect(trailing).left,
      greaterThan(tester.getRect(find.text(signature)).right),
    );
    final slot = find.text('Slot 345,678,901');
    expect(find.descendant(of: row, matching: slot), findsOneWidget);
    expect(tester.widget<Text>(slot).maxLines, 1);
    expect(
      tester.renderObject<RenderParagraph>(slot).didExceedMaxLines,
      isFalse,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1 min ago'), findsOneWidget);
    await tester.pump(const Duration(minutes: 4));
    expect(find.text('5 min ago'), findsOneWidget);
    await tester.pump(const Duration(minutes: 55));
    expect(find.text('1 hour ago'), findsOneWidget);
    await tester.pump(const Duration(hours: 22));
    expect(find.text('23 hours ago'), findsOneWidget);
    await tester.pump(const Duration(hours: 1));
    expect(find.text('1 day ago'), findsOneWidget);
    await tester.pump(const Duration(days: 5));
    expect(find.text('6 days ago'), findsOneWidget);
    await tester.pump(const Duration(days: 1));
    expect(
      find.text(time.toLocal().toIso8601String().split('T').first),
      findsOneWidget,
    );
    expect(mainnet.heads, hasLength(1));
    expect(mainnet.pages, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('replaces a pending timestamp when the block time changes', (
    tester,
  ) async {
    await openHistory(tester);
    final now = clock.now();
    final head = mainnet.heads.single;
    head.add(
      window([]).copyWith(
        entries: [
          entry(
            2,
          ).copyWith(blockTime: BlockTime(now.add(const Duration(seconds: 5)))),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Just now'), findsOneWidget);
    head.add(
      window([]).copyWith(
        entries: [
          entry(2).copyWith(
            blockTime: BlockTime(now.subtract(const Duration(hours: 2))),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 hours ago'), findsOneWidget);
    head.add(window([2]));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(hours: 1));
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'memo 2')).trailing,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpPageRequest(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  TokenAccount tokenAccount(int id, {int mint = 30, bool associated = true}) {
    return TokenAccount(
      owner: first,
      mint: MintAccountAddress(AccountAddress(Uint8List(32)..last = mint)),
      address: TokenAccountAddress(AccountAddress(Uint8List(32)..last = id)),
      lamports: Lamports(BigInt.one),
      data: AccountData(Uint8List(0)),
      program: TokenProgram.original,
      amount: TokenAmount(BigInt.zero),
      delegatedAmount: TokenAmount(BigInt.zero),
      isAssociated: associated,
    );
  }

  void expectAddressChip(
    WidgetTester tester,
    AccountAddress address,
    Type avatar,
  ) {
    final chip = find.byType(FilterChip);
    expect(tester.widget<FilterChip>(chip).selected, isFalse);
    expect(tester.widget<FilterChip>(chip).showCheckmark, isFalse);
    expect(
      find.descendant(of: chip, matching: find.byType(avatar)),
      findsOneWidget,
    );
    final label = find.descendant(
      of: chip,
      matching: find.text(address.toBase58()),
    );
    final text = tester.widget<Text>(label);
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    final surface = find
        .ancestor(of: label, matching: find.byType(Material))
        .first;
    final bounds = tester.getRect(surface);
    final image = tester.getRect(
      find.descendant(of: chip, matching: find.byType(FittedBox)).first,
    );
    final arrow = tester.getRect(
      find.descendant(of: chip, matching: find.byIcon(Icons.arrow_drop_down)),
    );
    expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
    expect(bounds.height, 32);
    expect(image.size, const Size.square(24));
    expect(image.left - bounds.left, 4);
    expect(tester.getRect(label).left - image.right, 4);
    expect(arrow.left - tester.getRect(label).right, 4);
    expect(bounds.right - arrow.right, 8);
    expect(
      tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
      isTrue,
    );
  }

  for (final width in [390.0, 760.0, 1400.0]) {
    testWidgets('history address filter switches a single watch at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 850);
      addTearDown(tester.view.reset);
      final tokens = _TokenAccounts();
      final other = tokenAccount(42, associated: false);
      tokens.accounts.addAll([
        tokenAccount(41),
        other,
        tokenAccount(43, mint: 31),
      ]);
      final mints = _Mints();
      final registry = _Registry();
      final reader = _TransactionReader();
      await openHistory(
        tester,
        tokenAccountReader: tokens,
        transactionReader: (_) => reader,
        mintReader: mints,
        registry: registry,
      );
      mainnet.heads.single.add(window([3, 2]));
      await tester.pumpAndSettle();
      expect(tokens.owners, isEmpty);
      expect(mainnet.addresses, [first]);
      expectAddressChip(tester, first, AccountAddressAvatar);
      if (width == 1400) {
        await tester.tap(find.text('memo 3'));
        await tester.pump();
        reader.requests.single.complete(transaction(3));
        await tester.pumpAndSettle();
        expect(find.byType(TransactionDetailView), findsOneWidget);
      }

      await tester.tap(find.byType(FilterChip));
      await tester.pumpAndSettle();
      expect(
        find.byType(BottomSheet),
        width == 390 ? findsOneWidget : findsNothing,
      );
      expect(find.text('Wallet account'), findsNothing);
      expect(find.text('Owner'), findsNothing);
      final options = find.byType(width == 390 ? ListTile : MenuItemButton);
      final owner = find.descendant(
        of: options,
        matching: find.text(first.toBase58()),
      );
      expect(owner, findsOneWidget);
      final ownerRow = find.ancestor(of: owner, matching: options);
      expect(
        tester.getBottomLeft(ownerRow).dy,
        lessThan(tester.getTopLeft(find.text('Token accounts')).dy),
      );
      final ownerCheck = find.descendant(
        of: ownerRow,
        matching: find.byIcon(Icons.check),
      );
      expect(
        tester.getRect(ownerCheck).right,
        lessThan(tester.getTopLeft(owner).dx),
      );
      expect(
        find.descendant(
          of: ownerRow,
          matching: find.byType(AccountAddressAvatar),
        ),
        findsNothing,
      );
      final theme = Theme.of(tester.element(owner));
      final colors = theme.colorScheme;
      double contrast(Color first, Color second) {
        final a = first.computeLuminance() + 0.05;
        final b = second.computeLuminance() + 0.05;
        return a > b ? a / b : b / a;
      }

      final panel = tester.widget<Material>(
        find
            .ancestor(
              of: find.text('Token accounts'),
              matching: find.byType(Material),
            )
            .first,
      );
      final checkColor = IconTheme.of(tester.element(ownerCheck)).color!;
      final labelColor = DefaultTextStyle.of(tester.element(owner))
          .style
          .color!;
      expect(checkColor, colors.onTertiaryContainer);
      expect(labelColor, colors.onTertiaryContainer);
      expect(
        contrast(checkColor, colors.tertiaryContainer),
        greaterThanOrEqualTo(3),
      );
      expect(
        contrast(labelColor, colors.tertiaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      const selectedShape = RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      );
      const normalShape = RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      );
      if (width == 390) {
        final tile = tester.widget<ListTile>(ownerRow);
        expect(tile.selected, isTrue);
        expect(tile.selectedTileColor, colors.tertiaryContainer);
        expect(tile.shape, selectedShape);
        expect(tile.subtitle, isNull);
      } else {
        final historyTile = tester.widget<Material>(
          find
              .ancestor(
                of: find.widgetWithText(ListTile, 'memo 2'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(panel.color, colors.surfaceContainerHighest);
        expect(panel.elevation, greaterThan(historyTile.elevation));
        expect(contrast(panel.color!, historyTile.color!), greaterThan(1.3));
        final button = tester.widget<MenuItemButton>(ownerRow);
        expect(button.style?.shape?.resolve({}), selectedShape);
        expect(theme.menuButtonTheme.style?.shape?.resolve({}), normalShape);
        expect(
          button.style?.backgroundColor?.resolve({}),
          colors.tertiaryContainer,
        );
      }
      expect(find.byType(TokenAccountAvatar), findsNWidgets(3));
      expect(
        tester.getTopLeft(find.text('Token accounts')).dx,
        tester.getTopLeft(find.byType(TokenAccountAvatar).first).dx,
      );
      expect(
        tester.widget<Text>(find.text(other.address.value.toBase58())).overflow,
        TextOverflow.ellipsis,
      );
      expect(find.text('USD Coin'), findsNWidgets(2));
      expect(
        tester.widget<Text>(find.text('USD Coin').first).style?.fontSize,
        theme.textTheme.bodySmall?.fontSize,
      );
      expect(find.text('USDC'), findsNothing);
      expect(find.text('USDT'), findsOneWidget);
      final address = find.text(other.address.value.toBase58());
      expect(
        tester.getTopLeft(address).dy,
        lessThan(tester.getTopLeft(find.text('USD Coin').last).dy),
      );
      expect(mints.batches.single, {for (final a in tokens.accounts) a.mint});
      expect(registry.batches, hasLength(1));
      expect(tokens.owners, [first]);
      expect(mainnet.addresses, [first]);
      await tester.tap(address);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(mainnet.addresses, [first, other.address.value]);
      expect(mainnet.heads.first.hasListener, isFalse);
      expect(find.text('memo 3'), findsNothing);
      expect(container.read(routerProvider).state.uri.path, '/transactions');
      mainnet.heads.last.add(window([6]));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionDetailView), findsNothing);
      if (width == 1400) {
        expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      }
      expect(find.text('memo 6'), findsOneWidget);
      expectAddressChip(tester, other.address.value, TokenAccountAvatar);
      expect(find.textContaining('USDC'), findsNothing);
      expect(find.text('USD Coin'), findsNothing);
      expect(container.read(currentWalletAccountAddressProvider).value, first);
      await tester.tap(find.byType(FilterChip));
      await tester.pumpAndSettle();
      expect(ownerCheck, findsNothing);
      if (width == 390) {
        expect(tester.widget<ListTile>(ownerRow).shape, normalShape);
      }
      final ownerAvatar = find.descendant(
        of: ownerRow,
        matching: find.byType(AccountAddressAvatar),
      );
      expect(
        tester.getTopLeft(find.text('Token accounts')).dx,
        tester.getTopLeft(ownerAvatar).dx,
      );
      final tokenAddress = find.descendant(of: options, matching: address);
      final tokenRow = find.ancestor(of: tokenAddress, matching: options);
      final tokenCheck = find.descendant(
        of: tokenRow,
        matching: find.byIcon(Icons.check),
      );
      expect(
        tester.getRect(tokenCheck).right,
        lessThan(tester.getTopLeft(tokenAddress).dx),
      );
      expect(
        find.descendant(
          of: tokenRow,
          matching: find.byType(TokenAccountAvatar),
        ),
        findsNothing,
      );
      await tester.tap(owner);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(mainnet.addresses, [first, other.address.value, first]);
      mainnet.heads.last.add(window([]));
      await tester.pumpAndSettle();
      expect(find.text('No transactions.'), findsOneWidget);
      expectAddressChip(tester, first, AccountAddressAvatar);
    });
  }

  testWidgets(
    'history address filter survives resizing and resets on cluster change',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 850);
      addTearDown(tester.view.reset);
      final tokens = _TokenAccounts();
      final token = tokenAccount(41);
      tokens.accounts.add(token);
      await openHistory(
        tester,
        tokenAccountReader: tokens,
        mintReader: _Mints(),
      );
      mainnet.heads.single.add(window([]));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilterChip));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TokenAccountAvatar));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      mainnet.heads.last.add(window([3]));
      await tester.pumpAndSettle();
      for (final width in [1400.0, 390.0]) {
        tester.view.physicalSize = Size(width, 850);
        await tester.pumpAndSettle();
        expectAddressChip(tester, token.address.value, TokenAccountAvatar);
        expect(find.text('memo 3'), findsOneWidget);
        await tester.tap(find.byType(FilterChip));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Token account'));
        await tester.pumpAndSettle();
        expect(mainnet.addresses, [first, token.address.value]);
      }
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await tester.pumpAndSettle();
      expect(mainnet.heads.any((head) => head.hasListener), isFalse);
      expect(custom.heads.any((head) => head.hasListener), isFalse);
      await tester.tap(find.text('History'));
      await tester.pump();
      await tester.pump();
      expect(custom.addresses, everyElement(first));
      custom.heads.singleWhere((head) => head.hasListener).add(window([]));
      await tester.pumpAndSettle();
      expectAddressChip(tester, first, AccountAddressAvatar);
      expect(find.text('memo 3'), findsNothing);
    },
  );

  testWidgets(
    'history address filter discards late pages with the same cursor',
    (
      tester,
    ) async {
      final tokens = _TokenAccounts();
      final token = tokenAccount(41);
      tokens.accounts.add(token);
      await openHistory(
        tester,
        tokenAccountReader: tokens,
        mintReader: _Mints(),
        registry: _Registry(),
      );
      mainnet.heads.single.add(window([5], hasOlder: true));
      await pumpPageRequest(tester);
      expect(mainnet.pages, hasLength(1));
      await tester.tap(find.byType(FilterChip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      await tester.tap(find.byType(TokenAccountAvatar));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(mainnet.addresses, [first, token.address.value]);
      mainnet.heads.last.add(window([5], hasOlder: true));
      await pumpPageRequest(tester);
      expect(mainnet.cursors, [entry(5).signature, entry(5).signature]);
      mainnet.pages.first.complete(window([4]));
      await tester.pump();
      expect(find.text('memo 4'), findsNothing);
      mainnet.pages.last.complete(window([2]));
      await tester.pumpAndSettle();
      expect(find.text('memo 2'), findsOneWidget);
      expect(find.text('memo 4'), findsNothing);
    },
  );

  testWidgets(
    'keeps the selected signature across layout sizes and returns to the list',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 840);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await openHistory(tester);
      mainnet.heads.single.add(window([3, 2], hasOlder: true));
      await pumpPageRequest(tester);
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      expect(find.byType(TransactionHistoryView), findsOneWidget);

      mainnet.pages.single.complete(window([1]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 1'));
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/transactions/${entry(1).signature.toBase58()}',
      );
      final list = find.byType(TransactionHistoryView);
      final detail = find.byType(TransactionDetailView);
      expect(
        find.descendant(of: detail, matching: findDetailText('Slot 1')),
        findsOneWidget,
      );
      final local = entry(1).blockTime!.value.toLocal();
      final iso = tester
          .widget<Text>(
            find.descendant(
              of: detail,
              matching: find.textContaining(
                RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$'),
              ),
            ),
          )
          .data!;
      expect(iso, startsWith(local.toIso8601String().split('.').first));
      expect(DateTime.parse(iso), local.toUtc());
      final listScroll = find.byKey(
        const PageStorageKey('transaction-history'),
      );
      final firstRow = find
          .descendant(of: list, matching: find.byType(ListTile))
          .first;
      final viewport = tester.getRect(listScroll);
      expect(viewport.right, tester.getRect(detail).left);
      expect(tester.getRect(firstRow).right, viewport.right - 16);
      expect(tester.getRect(firstRow).left, viewport.left + 16);
      final scrollbars = find.bySubtype<RawScrollbar>();
      expect(find.descendant(of: list, matching: scrollbars), findsNothing);
      expect(find.descendant(of: detail, matching: scrollbars), findsNothing);
      final scroll = find.descendant(
        of: detail,
        matching: find.byType(ListView),
      );
      final fields = find
          .descendant(of: scroll, matching: find.byType(Column))
          .first;
      expect(tester.getSize(scroll).width, tester.getSize(detail).width);
      expect(tester.getSize(scroll).width, greaterThan(752));
      expect(tester.getSize(fields).width, 720);
      expect(tester.getRect(fields).left, tester.getRect(scroll).left + 16);
      expect(find.byType(DetailPanePlaceholder), findsNothing);
      expect(
        find.descendant(of: detail, matching: find.text('BlockhashNotFound')),
        findsOneWidget,
      );
      final selected = find.ancestor(
        of: find.descendant(of: list, matching: find.text('memo 1')),
        matching: find.byType(ListTile),
      );
      expect(tester.widget<ListTile>(selected).selected, isTrue);
      final colors = Theme.of(tester.element(selected)).colorScheme;
      final cross = tester.widget<ListTile>(selected).leading! as Icon;
      expect(cross.icon, Icons.close);
      expect(cross.color, colors.error);
      expect(tester.getSize(find.byWidget(cross)), const Size.square(24));
      await tester.tap(
        find.descendant(of: list, matching: find.text('memo 2')),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: detail, matching: find.text('memo 2')),
        findsOneWidget,
      );
      expect(tester.widget<ListTile>(selected).selected, isFalse);
      final unselectedIcon = tester.widget<ListTile>(selected).leading! as Icon;
      expect(unselectedIcon.color, colors.error);

      // At this window width the rail leaves less than 840dp for History.
      tester.view.physicalSize = const Size(870, 840);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      expect(detail, findsOneWidget);
      expect(find.descendant(of: detail, matching: scrollbars), findsOneWidget);
      expect(tester.getSize(fields).width, tester.getSize(scroll).width - 32);
      expect(tester.getSize(fields).width, greaterThan(720));
      tester.view.physicalSize = const Size(390, 840);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Signature (Transaction ID)'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(list, findsOneWidget);
      expect(detail, findsNothing);
      await tester.tap(find.text('memo 1'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(1600, 840);
      await tester.pumpAndSettle();
      expect(tester.widget<ListTile>(selected).selected, isTrue);
      expect(
        find.descendant(of: detail, matching: find.text('memo 1')),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      expect(mainnet.heads, hasLength(1));
      expect(mainnet.pages, hasLength(1));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('keeps the list scroll position when returning from detail', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openHistory(tester);
    mainnet.heads.single.add(window(List.generate(30, (i) => 30 - i)));
    await tester.pumpAndSettle();
    final scroll = find.descendant(
      of: find.byType(TransactionHistoryView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('memo 16'),
      250,
      scrollable: scroll,
    );
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(scroll).position.pixels;
    expect(offset, greaterThan(0));
    await tester.tap(find.text('memo 16'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetailView), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(scroll).position.pixels, offset);
    expect(find.text('memo 16').hitTestable(), findsOneWidget);
    expect(mainnet.heads, hasLength(1));
  });

  testWidgets(
    'prefetches near the list end while the detail pane scrolls independently',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1500, 600);
      addTearDown(tester.view.reset);
      final reader = _TransactionReader();
      await openHistory(tester, transactionReader: (_) => reader);
      mainnet.heads.single.add(
        window(List.generate(30, (i) => 50 - i), hasOlder: true),
      );
      await tester.pumpAndSettle();
      expect(mainnet.pages, isEmpty);
      await tester.tap(find.text('memo 50'));
      await tester.pump();
      reader.requests.single.complete(transaction(50));
      await tester.pumpAndSettle();

      ScrollPosition positionOf(Type view) {
        final scrollable = find.descendant(
          of: find.byType(view),
          matching: find.byType(Scrollable),
        );
        return tester.state<ScrollableState>(scrollable).position;
      }

      final detail = positionOf(TransactionDetailView);
      expect(detail.maxScrollExtent, greaterThan(0));
      detail.jumpTo(detail.maxScrollExtent);
      await tester.pumpAndSettle();
      final list = positionOf(TransactionHistoryView);
      expect(list.pixels, 0);
      expect(mainnet.pages, isEmpty);
      list.jumpTo(list.maxScrollExtent - 1.5 * list.viewportDimension);
      await tester.pumpAndSettle();
      expect(mainnet.pages, isEmpty);
      list.jumpTo(list.maxScrollExtent - 0.5 * list.viewportDimension);
      await pumpPageRequest(tester);
      expect(list.extentAfter, greaterThan(0));
      expect(mainnet.cursors, [entry(21).signature]);
      list.jumpTo(list.maxScrollExtent);
      await pumpPageRequest(tester);
      final offset = list.pixels;
      expect(mainnet.pages, hasLength(1));
      mainnet.pages.single.complete(window([20, 19]));
      await tester.pumpAndSettle();
      expect(list.pixels, offset);
      list.jumpTo(list.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('memo 19').hitTestable(), findsOneWidget);
      expect(mainnet.pages, hasLength(1));
    },
  );

  testWidgets('stops auto-loading if an RPC page repeats its boundary', (
    tester,
  ) async {
    await openHistory(tester);
    mainnet.heads.single.add(window([2], hasOlder: true));
    await pumpPageRequest(tester);
    mainnet.pages.single.complete(window([2], hasOlder: true));
    await tester.pumpAndSettle();
    expect(mainnet.cursors, [entry(2).signature]);
    expect(find.text('memo 2'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
    'new signatures and older pages merge without losing rows or resubscribing',
    (tester) async {
      await openHistory(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      mainnet.heads.single.add(window([3, 2], hasOlder: true));
      await pumpPageRequest(tester);
      expect(find.text(entry(3).signature.toBase58()), findsOneWidget);

      await tester.pump();
      expect(mainnet.cursors, [entry(2).signature]);
      mainnet.heads.single.add(window([4, 3, 2], hasOlder: true));
      await tester.pump();
      mainnet.pages.single.complete(window([2, 1]));
      await tester.pumpAndSettle();
      for (final id in [4, 3, 2, 1]) {
        expect(find.text('memo $id'), findsOneWidget);
      }
      expect(
        tester.getTopLeft(find.text('memo 4')).dy,
        lessThan(tester.getTopLeft(find.text('memo 1')).dy),
      );
      expect(find.text('Slot 1'), findsOneWidget);
      expect(find.text('Failed · Finalized'), findsNothing);
      expect(find.text('Succeeded · Finalized'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(mainnet.heads, hasLength(1));
    },
  );

  testWidgets(
    'handles initial failure, empty history, refresh recovery and an older-page retry',
    (tester) async {
      await openHistory(tester);
      final failure = TransactionHistoryReadFailed(Exception('offline'));
      mainnet.heads.single.addError(failure);
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.pump();
      mainnet.heads.last.add(window([]));
      await tester.pumpAndSettle();
      expect(find.text('No transactions.'), findsOneWidget);
      final page = window([3], hasOlder: true);
      mainnet.heads.last.add(page);
      await pumpPageRequest(tester);

      mainnet.pages.single.completeError(failure);
      await tester.pump();
      await tester.pump();
      final loadingOlder = find.byType(CircularProgressIndicator);
      expect(loadingOlder, findsOneWidget);
      expect(
        tester.getTopLeft(loadingOlder).dy,
        greaterThan(tester.getBottomLeft(find.text('memo 3')).dy),
      );
      expect(find.text('memo 3'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      mainnet.pages.last.complete(window([2], hasOlder: true));
      await pumpPageRequest(tester);
      expect(mainnet.cursors, [
        entry(3).signature,
        entry(3).signature,
        entry(2).signature,
      ]);
      mainnet.heads.last.addError(failure);
      await tester.pump();
      await tester.pump();
      final refreshing = find.byType(LinearProgressIndicator);
      final firstTile = find.widgetWithText(ListTile, 'memo 3');
      expect(
        tester.getTopLeft(firstTile).dy - tester.getBottomLeft(refreshing).dy,
        12,
      );
      expect(find.text('memo 2'), findsOneWidget);
      expect(find.text('memo 3'), findsOneWidget);
      mainnet.heads.last.add(page);
      await pumpPageRequest(tester);
      expect(find.byType(LinearProgressIndicator), findsNothing);

      expect(mainnet.cursors.last, entry(2).signature);
      mainnet.pages.last.complete(window([]));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('memo 2'), findsOneWidget);
    },
  );

  for (final width in [390.0, 1600.0]) {
    testWidgets(
      'keeps the refresh indicator above the scrolling history at width $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 740);
        addTearDown(tester.view.reset);
        await openHistory(tester);
        mainnet.heads.single.add(window(List.generate(30, (i) => 30 - i)));
        await tester.pumpAndSettle();
        mainnet.heads.single.addError(
          TransactionHistoryReadFailed(Exception('offline')),
        );
        await tester.pump();
        await tester.pump();
        final indicator = find.byType(LinearProgressIndicator);
        final bounds = tester.getRect(indicator);
        final scroll = find.descendant(
          of: find.byType(TransactionHistoryView),
          matching: find.byType(Scrollable),
        );
        await tester.drag(scroll, const Offset(0, -200));
        await tester.pump();
        expect(
          tester.state<ScrollableState>(scroll).position.pixels,
          greaterThan(0),
        );
        expect(tester.getRect(indicator), bounds);
        expect(tester.getRect(scroll).top, bounds.bottom + 12);
      },
    );
  }

  testWidgets('cancels a pending page retry when the owner changes', (
    tester,
  ) async {
    await openHistory(tester);
    mainnet.heads.single.add(window([3], hasOlder: true));
    await pumpPageRequest(tester);

    mainnet.pages.single.completeError(
      TransactionHistoryReadFailed(Exception()),
    );
    await tester.pump();
    await tester.pump();
    expect(mainnet.cursors, [entry(3).signature]);

    await container
        .read(currentWalletAccountAddressProvider.notifier)
        .select(second);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(mainnet.cursors, [entry(3).signature]);
    await tester.tap(find.text('History'));
    await tester.pump();
    await tester.pump();
    mainnet.heads.last.add(window([6], hasOlder: true));
    await tester.pump(const Duration(seconds: 2));
    await pumpPageRequest(tester);
    expect(mainnet.cursors, [entry(3).signature, entry(6).signature]);
    mainnet.pages.last.complete(window([]));
    await tester.pumpAndSettle();
  });

  testWidgets('ignores an older page when its live boundary is replaced', (
    tester,
  ) async {
    await openHistory(tester);
    mainnet.heads.single.add(window([5, 3], hasOlder: true));
    await pumpPageRequest(tester);

    mainnet.heads.single.add(window([5, 4], hasOlder: true));
    await pumpPageRequest(tester);
    mainnet.pages.first.complete(window([2]));
    await pumpPageRequest(tester);
    expect(find.text('memo 2'), findsNothing);
    expect(find.text('memo 3'), findsNothing);

    expect(mainnet.cursors.last, entry(4).signature);
    mainnet.pages.last.complete(window([1]));
    await tester.pumpAndSettle();
    expect(find.text('memo 1'), findsOneWidget);
  });

  testWidgets(
    'replaces history when the address, cluster or endpoint changes, ignoring pending pages',
    (tester) async {
      await openHistory(tester);
      mainnet.heads.single.add(window([2], hasOlder: true));
      await pumpPageRequest(tester);

      await container
          .read(currentWalletAccountAddressProvider.notifier)
          .select(second);
      await tester.pumpAndSettle();
      expect(mainnet.heads.every((head) => !head.hasListener), isTrue);
      await tester.tap(find.text('History'));
      await tester.pump();
      await tester.pump();
      expect(mainnet.addresses.last, second);
      expect(mainnet.heads.first.hasListener, isFalse);
      mainnet.pages.single.complete(window([1]));
      mainnet.heads.last.add(window([4]));
      await tester.pumpAndSettle();
      expect(find.text('memo 1'), findsNothing);
      expect(find.text('memo 2'), findsNothing);
      expect(find.text('memo 4'), findsOneWidget);

      final watches = mainnet.heads.length;
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(Cluster.devnet, Cluster.mainnet.defaultEndpoint);
      await tester.pumpAndSettle();
      expect(mainnet.heads, hasLength(watches));
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await tester.pumpAndSettle();
      expect(mainnet.heads.last.hasListener, isFalse);
      await tester.tap(find.text('History'));
      await tester.pump();
      await tester.pump();
      expect(find.text('memo 4'), findsNothing);
      expect(mainnet.heads.length, greaterThan(watches));
      expect(mainnet.addresses.last, second);
      mainnet.heads.last.add(window([5]));
      await tester.pumpAndSettle();
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(
            Cluster.devnet,
            RpcEndpoint(Uri.https('custom.test', '/rpc')),
          );
      await tester.pump();
      await tester.pump();
      expect(find.text('memo 5'), findsNothing);
      expect(custom.addresses, [second]);
      custom.heads.single.add(window([]));
      await tester.pumpAndSettle();
      expect(find.text('No transactions.'), findsOneWidget);
    },
  );
}
