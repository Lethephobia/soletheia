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
import 'package:soletheia/nft.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/token/sol_avatar.dart';
import 'package:soletheia/token/token_account_avatar.dart';
import 'package:soletheia/token/token_amount_label.dart';
import 'package:soletheia/token/token_avatar.dart';
import 'package:soletheia/token/token_detail_field.dart';
import 'package:soletheia/token/token_field_label.dart';
import 'package:soletheia/transaction/instruction_address_label.dart';
import 'package:soletheia/transaction/instruction_dialog_title.dart';
import 'package:soletheia/transaction/instruction_wallet_tile.dart';
import 'package:soletheia/transaction/transaction_balance_changes.dart';
import 'package:soletheia/transaction/transaction_wallet_address.dart';
import 'package:soletheia/transaction/transfer_field_avatar.dart';
import 'package:soletheia/view/close_account_instruction_edit.dart';
import 'package:soletheia/view/mpl_core_transfer_v1_instruction_edit.dart';
import 'package:soletheia/view/nft_detail.dart';
import 'package:soletheia/view/nft_send.dart';
import 'package:soletheia/view/token_account_detail.dart';
import 'package:soletheia/view/token_holding_detail.dart';
import 'package:soletheia/view/token_list/sol_balance_card.dart';
import 'package:soletheia/view/transaction_creation.dart';
import 'package:soletheia/view/transaction_creation/transaction_creation_view_model.dart';
import 'package:soletheia/view/transaction_detail.dart';
import 'package:soletheia/view/transaction_review.dart';
import 'package:soletheia/view/transaction_review/transaction_review_account_tile.dart';
import 'package:soletheia/view/transaction_review/transaction_review_instruction_dialog.dart';
import 'package:soletheia/view/transaction_review/transaction_review_instruction_tile.dart';
import 'package:soletheia/view/transaction_review/transaction_review_settings.dart';
import 'package:soletheia/view/transaction_review/transaction_review_summary.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
import '../../support/test_mint_account_reader.dart';
import '../../support/test_fungible_token_holding_reader.dart';
import '../../support/test_token2022_nft_standard.dart';
import '../../support/wallet_account_test_container.dart';

class _ReviewBlockhashReader implements BlockhashReader {
  int calls = 0;
  int transientFailures = 0;

  @override
  Future<LatestBlockhash> fetchLatest() async {
    calls++;
    if (calls <= transientFailures) {
      throw BlockhashReadFailed(TimeoutException('offline'));
    }
    return LatestBlockhash(
      blockhash: Blockhash(Uint8List(32)..first = calls),
      contextSlot: Slot(100),
      lastValidBlockHeight: BlockHeight(BigInt.from(1200)),
    );
  }
}

class _ReviewBuilder implements TransactionBuilder {
  final drafts = <TransactionDraft>[];
  final additionalAccounts = <TransactionAccount>[];

  @override
  Future<BuiltTransaction> build({
    required TransactionDraft draft,
    required Blockhash recentBlockhash,
    required TransactionConfig config,
  }) async {
    drafts.add(draft);
    return BuiltTransaction(
      transaction: SignableTransaction(Uint8List.fromList([drafts.length])),
      accounts: [
        TransactionAccount(
          pubkey: draft.feePayer,
          signer: true,
          writable: true,
          source: TransactionAccountSource.transaction,
        ),
        ...additionalAccounts,
      ],
    );
  }
}

class _ReviewSimulator implements TransactionSimulator {
  int calls = 0;
  TransactionExecutionError? error;
  Completer<void>? pending;
  List<Lamports> preBalances = [Lamports(BigInt.from(1000000000))];
  List<Lamports> postBalances = [Lamports(BigInt.zero)];
  List<TransactionTokenBalance>? postTokenBalances;
  List<String>? logs;

  @override
  Future<TransactionSimulation> simulate(
    SignableTransaction transaction, {
    required Slot minContextSlot,
  }) async {
    calls++;
    if (pending case final response?) await response.future;
    return TransactionSimulation(
      contextSlot: Slot(100 + calls),
      err: error,
      unitsConsumed: ComputeUnits(BigInt.from(2000)),
      loadedAccountsDataSize: TransactionByteSize(3000),
      fee: Lamports(BigInt.from(5000)),
      preBalances: preBalances,
      postBalances: postBalances,
      preTokenBalances: const [],
      postTokenBalances: postTokenBalances,
      logs: logs ?? ['Simulation log $calls'],
    );
  }
}

class _Signer implements TransactionSigner {
  final requests = <List<AccountAddress>>[];
  TransactionSignerException? error;

  @override
  Future<TransactionSigningResult> sign({
    required SignableTransaction transaction,
    required List<AccountAddress> signers,
  }) async {
    requests.add(signers);
    if (error case final failure?) throw failure;
    return TransactionSigningResult.signed(
      SignedTransaction(transaction.bytes),
    );
  }
}

class _Sender implements TransactionSender {
  final signature = TransactionSignature(Uint8List(64)..first = 42);
  final transactions = <SignedTransaction>[];
  TransactionSenderException? error;

  @override
  Future<TransactionSignature> send(
    SignedTransaction transaction, {
    required Slot minContextSlot,
  }) async {
    transactions.add(transaction);
    if (error case final failure?) throw failure;
    return signature;
  }
}

class _SubmittedTransactionReader implements TransactionReader {
  _SubmittedTransactionReader(this.payer);

  final AccountAddress payer;
  final signatures = <TransactionSignature>[];

  @override
  Stream<Transaction?> watchBySignature(TransactionSignature signature) {
    return fetchBySignature(signature).asStream();
  }

  @override
  Future<Transaction?> fetchBySignature(TransactionSignature signature) async {
    signatures.add(signature);
    return Transaction(
      version: TransactionVersion.v1,
      recentBlockhash: Blockhash(Uint8List(32)..last = 9),
      serializedSize: TransactionByteSize(138),
      slot: Slot(105),
      blockTime: null,
      signatures: [signature],
      accounts: [
        TransactionAccount(
          pubkey: payer,
          signer: true,
          writable: true,
          source: TransactionAccountSource.transaction,
        ),
      ],
      instructions: [],
      meta: null,
    );
  }
}

class _Tracker implements TransactionSubmissionTracker {
  final requests = <(TransactionSignature, BlockHeight)>[];
  final updates = StreamController<TransactionSubmissionStatus>.broadcast();

  @override
  Stream<TransactionSubmissionStatus> watch(
    TransactionSignature signature, {
    required BlockHeight lastValidBlockHeight,
  }) {
    requests.add((signature, lastValidBlockHeight));
    return updates.stream;
  }
}

class _ReviewAccounts extends TestChainAccounts {
  _ReviewAccounts(super.holdings);

  final batches = <Set<AccountAddress>>[];
  Completer<void>? pending;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) async* {
    if (pending case final request?) await request.future;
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

class _CoreMetadataReader implements TokenOffchainMetadataReader {
  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    return TokenOffchainMetadata(
      json: const TokenMetadataJson(
        '{"symbol":"IRIS","image":"https://example.test/iris.png"}',
      ),
      image: TokenImageUri(Uri.parse('https://example.test/iris.png')),
      symbol: const TokenSymbol('IRIS'),
    );
  }
}

class _NftReader implements NftReader {
  final changes = StreamController<List<Nft>>.broadcast();

  @override
  Stream<List<Nft>> watchByOwner(AccountAddress owner) => changes.stream;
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

class _TokenAccounts implements TokenAccountReader {
  _TokenAccounts(this.accounts);

  final List<TokenAccount> accounts;

  @override
  Stream<List<TokenAccount>> watchByOwner(AccountAddress owner) {
    return Stream.value(
      accounts.where((account) => account.owner == owner).toList(),
    );
  }
}

class _Holdings extends TestFungibleTokenHoldingReader {
  _Holdings(this.holdings);

  final List<FungibleTokenHolding> holdings;
  final changes = StreamController<List<FungibleTokenHolding>>.broadcast();

  @override
  Stream<List<FungibleTokenHolding>> holdingsFor(AccountAddress owner) async* {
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
  late _ReviewBlockhashReader blockhashReader;
  late _ReviewBuilder builder;
  late _ReviewSimulator simulator;
  late _Signer signer;
  late _Sender sender;
  late _Tracker tracker;
  late _SubmittedTransactionReader submittedReader;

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

  void expectSuggestionMenuColor(WidgetTester tester, Finder option) {
    final panel = find
        .ancestor(of: option, matching: find.byType(Material))
        .first;
    final theme = Theme.of(tester.element(option));
    expect(
      tester.widget<Material>(panel).color,
      theme.menuTheme.style!.backgroundColor!.resolve({}),
    );
  }

  void expectInstructionAvatars(
    WidgetTester tester,
    Finder tile,
    List<AccountAddress> addresses,
  ) {
    final labels = find.descendant(
      of: tile,
      matching: find.byType(InstructionAddressLabel),
    );
    expect(labels, findsNWidgets(addresses.length));
    for (final (index, address) in addresses.indexed) {
      final label = labels.at(index);
      final avatar = find
          .descendant(of: label, matching: find.byType(FittedBox))
          .first;
      final text = find.descendant(
        of: label,
        matching: find.text(address.toBase58()),
      );
      expect(tester.getSize(avatar), const Size.square(16));
      expect(
        tester.getTopLeft(text).dx - tester.getTopRight(avatar).dx,
        closeTo(4, 0.01),
      );
      expect(tester.getCenter(text).dy, tester.getCenter(avatar).dy);
      expect(tester.widget<Text>(text).maxLines, 1);
    }
  }

  void expectCloseSubtitle(WidgetTester tester, TokenAccount source) {
    final tile = find.widgetWithText(ListTile, 'Close account');
    expectInstructionAvatars(tester, tile, [source.address.value]);
    final subtitle = find.byWidget(tester.widget<ListTile>(tile).subtitle!);
    final avatar = tester.widget<TokenAccountAvatar>(
      find.descendant(of: subtitle, matching: find.byType(TokenAccountAvatar)),
    );
    expect(avatar.owner, source.owner);
    expect(avatar.info.symbol?.value, 'EX');
    expect(
      find.descendant(of: subtitle, matching: find.textContaining('EX')),
      findsNothing,
    );
    expect(
      find.descendant(of: subtitle, matching: find.byIcon(Icons.arrow_forward)),
      findsNothing,
    );
  }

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

  Future<void> expectFieldProgress(
    WidgetTester tester,
    Finder field,
    String label,
    VoidCallback resolve,
  ) async {
    await tester.pump();
    final progress = find.descendant(
      of: field,
      matching: find.byType(CircularProgressIndicator),
    );
    final spinner = tester.widget<CircularProgressIndicator>(progress);
    expect(spinner.strokeWidth, 2);
    expect(spinner.semanticsLabel, label);
    expect(tester.getSize(progress), const Size.square(20));
    final center = tester.getCenter(progress) - tester.getTopLeft(field);
    final input = find.descendant(
      of: field,
      matching: find.byType(EditableText),
    );
    final textInset = tester.getTopLeft(input).dx - tester.getTopLeft(field).dx;
    resolve();
    await tester.pumpAndSettle();
    expect(progress, findsNothing);
    final avatar = find.descendant(
      of: field,
      matching: find.byType(TransferFieldAvatar),
    );
    expect(tester.getCenter(avatar) - tester.getTopLeft(field), center);
    expect(
      tester.getTopLeft(input).dx - tester.getTopLeft(field).dx,
      textInset,
    );
  }

  Future<void> openTokens(
    WidgetTester tester,
    double width, {
    SolBalanceReader? solReader,
    MintAccountReader? mintReader,
    _Holdings? holdings,
    AccountReader? accounts,
    NftReader? nftReader,
    TokenOffchainMetadataReader? offchainReader,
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
    blockhashReader = _ReviewBlockhashReader();
    builder = _ReviewBuilder();
    simulator = _ReviewSimulator();
    signer = _Signer();
    sender = _Sender();
    submittedReader = _SubmittedTransactionReader(first);
    tracker = _Tracker();
    addTearDown(tracker.updates.close);
    container = await walletAccountTestContainer(
      blockhashReader: blockhashReader,
      transactionBuilder: builder,
      transactionSimulator: simulator,
      transactionSigner: signer,
      transactionSender: sender,
      submissionTracker: tracker,
      transactionReader: (_) => submittedReader,
      accountAddressCurveChecker: _CurveChecker({
        first,
        second,
        address(42),
        address(53),
      }),
      associatedTokenAccountAddressDeriver: associatedAddressDeriver,
      repository: repository,
      destinationHistory: history,
      nftReader: nftReader == null ? null : (_) => nftReader,
      offchainReader: offchainReader,
      mintReader: mintReader,
      solReader: solReader == null ? null : (_) => solReader,
      holdingReader: holdings == null ? null : (_) => holdings,
      tokenAccountReader: holdings == null
          ? null
          : _TokenAccounts([
              for (final holding in holdings.holdings) ...holding.accounts,
            ]),
      accountReader: accounts == null ? null : (_) => accounts,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(find.byType(TransactionCreationFab), findsNothing);
  }

  Future<void> openHistory(
    WidgetTester tester,
    double width, {
    SolBalanceReader? solReader,
    MintAccountReader? mintReader,
    _Holdings? holdings,
    AccountReader? accounts,
  }) async {
    await openTokens(
      tester,
      width,
      solReader: solReader,
      mintReader: mintReader,
      holdings: holdings,
      accounts: accounts,
    );
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Scan QR code'), findsNothing);
  }

  for (final width in [390.0, 1200.0]) {
    testWidgets('Send SOL opens the editor before creating a draft at $width', (
      tester,
    ) async {
      final sol = _SolReader();
      addTearDown(sol.changes.close);
      await openTokens(tester, width, solReader: sol);
      final router = container.read(routerProvider);
      final send = find.descendant(
        of: find.byType(SolBalanceCard),
        matching: find.text('Send'),
      );
      final provider = transactionCreationViewModelProvider;
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), '/tokens/send');
      expect(
        find.byType(TransactionCreationView, skipOffstage: false),
        findsNothing,
      );
      expectFixedAddress(tester, 'Source');
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, second.toBase58());
      await tester.enterText(fields.last, '0.25');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), '/transactions/create');
      expect(find.byType(TransactionCreationView), findsOneWidget);
      expect(container.read(provider).requireValue!.instructions, [
        InstructionDraft.transferSol(
          source: first,
          destination: second,
          amount: TransferSolAmount.fixed(Lamports(BigInt.from(250000000))),
        ),
      ]);
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer SOL').hitTestable().last);
      await tester.pumpAndSettle();
      await tester.enterText(fields.first, second.toBase58());
      await tester.enterText(fields.last, '0.5');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.instructions, hasLength(2));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/tokens');
      expect(container.read(provider.exists), isFalse);
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.instructions, isEmpty);
    });

    testWidgets(
      'Close from token detail starts a draft and edits the refund at $width',
      (tester) async {
        final token = exampleToken();
        final source = token.accounts.first.copyWith(
          amount: TokenAmount(BigInt.zero),
          frozen: true,
          lamports: Lamports(BigInt.from(2039280)),
        );
        final holdings = _Holdings([
          token.copyWith(accounts: [source]),
        ]);
        addTearDown(holdings.changes.close);
        final chain = _ReviewAccounts(holdings.holdings);
        await openTokens(
          tester,
          width,
          holdings: holdings,
          accounts: chain,
          mintReader: chain.mintReader,
        );
        final router = container.read(routerProvider);
        final address = source.address.value.toBase58();
        router.go('/tokens/account/$address');
        await tester.pumpAndSettle();
        Future<void> openClose() async {
          final page = find.byType(TokenAccountDetailView);
          final close = find.descendant(of: page, matching: find.text('Close'));
          if (close.evaluate().isEmpty) {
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
                'Close',
              ),
            );
          } else {
            await tester.tap(close);
          }
          await tester.pumpAndSettle();
        }

        await openClose();
        expect(router.state.uri.path, '/tokens/close-account');
        expect(router.state.uri.queryParameters['account'], address);
        expect(
          find.textContaining('Current balance: 0.00203928 SOL'),
          findsOneWidget,
        );
        final destination = find.byType(TextFormField);
        expect(
          find.widgetWithText(TextFormField, first.toBase58()),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(find.text('Account')).dy,
          lessThan(tester.getTopLeft(destination).dy),
        );
        expect(
          tester.getTopLeft(destination).dy,
          lessThan(
            tester
                .getTopLeft(
                  find.widgetWithText(TransactionWalletAddress, 'Owner'),
                )
                .dy,
          ),
        );
        await tester.tap(
          width < 600 ? find.byTooltip('Close') : find.text('Cancel'),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/tokens/account/$address');
        await openClose();
        await tester.enterText(destination, 'bad');
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(find.text('Enter a valid Solana address.'), findsOneWidget);
        for (final size in [width == 390 ? 1200.0 : 390.0, width]) {
          tester.view.physicalSize = Size(size, 844);
          await tester.pumpAndSettle();
          expect(find.widgetWithText(TextFormField, 'bad'), findsOneWidget);
        }
        await tester.enterText(destination, address);
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('other than the account being closed'),
          findsOneWidget,
        );
        await tester.enterText(destination, first.toBase58());
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/transactions/create');
        final expected = CloseAccountInstructionDraft(
          tokenProgram: TokenProgram.original,
          account: source.address,
          destination: first,
          owner: first,
        );
        final provider = transactionCreationViewModelProvider;
        expect(container.read(provider).requireValue!.instructions, [expected]);
        expectCloseSubtitle(tester, source);
        await tester.tap(find.widgetWithText(ListTile, 'Close account'));
        await tester.pumpAndSettle();
        await tester.enterText(destination, second.toBase58());
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(container.read(provider).requireValue!.instructions, [
          expected.copyWith(destination: second),
        ]);
        await tester.tap(find.text('Review'));
        await tester.pumpAndSettle();
        expectCloseSubtitle(tester, source);
        expect(sender.transactions, isEmpty);
      },
    );

    testWidgets(
      'Add Burn checked validates, edits and respects prior burns at $width',
      (tester) async {
        final token = holding(10, TokenProgram.token2022, 2);
        final source = token.accounts.first.copyWith(closeAuthority: second);
        final frozen = token.accounts.last.copyWith(frozen: true);
        final holdings = _Holdings([
          token.copyWith(accounts: [source, frozen]),
        ]);
        addTearDown(holdings.changes.close);
        final chain = _ReviewAccounts(holdings.holdings);
        await openHistory(
          tester,
          width,
          holdings: holdings,
          accounts: chain,
          mintReader: chain.mintReader,
        );
        await tester.tap(find.byTooltip('Create transaction'));
        await tester.pumpAndSettle();
        Future<void> openBurn() async {
          await tester.tap(find.text('Add instruction'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Burn checked').hitTestable().last);
          await tester.pumpAndSettle();
          await tester.tap(
            find.byType(DropdownMenuFormField<TokenAccountAddress>),
          );
          await tester.pumpAndSettle();
          expect(find.text(frozen.address.value.toBase58()), findsNothing);
          await tester.tap(
            find.text(source.address.value.toBase58()).hitTestable().last,
          );
          await tester.pumpAndSettle();
        }

        await openBurn();
        expect(find.text('Burning tokens is irreversible.'), findsOneWidget);
        for (final input in ['0', '20000.01', '1.001']) {
          await tester.enterText(find.byType(TextFormField).last, input);
          await tester.tap(find.text('Add'));
          await tester.pumpAndSettle();
          expect(
            find.textContaining('Enter a positive amount'),
            findsOneWidget,
          );
        }
        await tester.tap(find.text('Max'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        List<InstructionDraft> instructions() => container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions;
        final burn = InstructionDraft.burnChecked(
          tokenProgram: source.program,
          account: source.address,
          mint: source.mint,
          authority: first,
          amount: source.amount,
          decimals: token.mintAccount.decimals,
        ) as BurnCheckedInstructionDraft;
        expect(instructions(), [burn]);
        await tester.tap(find.widgetWithText(ListTile, 'Burn checked'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).last, '1.25');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await openBurn();
        await tester.tap(find.text('Max'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(instructions(), [
          burn.copyWith(amount: TokenAmount(BigInt.from(125))),
          burn.copyWith(amount: TokenAmount(BigInt.from(1999875))),
        ]);
      },
    );

    for (final fixed in [true, false]) {
      testWidgets(
        'Burn from ${fixed ? "token account" : "holding"} starts a draft only on save at $width',
        (tester) async {
          final token = exampleToken();
          final source = fixed ? token.accounts.first : token.accounts.last;
          final holdings = _Holdings([
            token,
            holding(20, TokenProgram.token2022, 3),
          ]);
          addTearDown(holdings.changes.close);
          final chain = _ReviewAccounts(holdings.holdings);
          await openTokens(
            tester,
            width,
            holdings: holdings,
            accounts: chain,
            mintReader: chain.mintReader,
          );
          final router = container.read(routerProvider);
          final mint = source.mint.value.toBase58();
          router.go(
            fixed
                ? '/tokens/account/${source.address.value.toBase58()}'
                : TokenHoldingDetailRoute(mint: mint).location,
          );
          await tester.pumpAndSettle();
          final page = find.byType(
            fixed ? TokenAccountDetailView : TokenHoldingDetailView,
          );
          final button = find.descendant(
            of: page,
            matching: find.widgetWithText(FilledButton, 'Burn'),
          );
          if (button.evaluate().isEmpty) {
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
                'Burn',
              ),
            );
          } else {
            await tester.tap(button);
          }
          await tester.pumpAndSettle();
          expect(
            find.byType(TransactionCreationView, skipOffstage: false),
            findsNothing,
          );
          final field = find.byType(DropdownMenuFormField<TokenAccountAddress>);
          if (fixed) {
            expect(field, findsNothing);
            final account = find.widgetWithText(
              TransactionWalletAddress,
              'Account',
            );
            expect(
              tester.widget<TransactionWalletAddress>(account).address,
              source.address.value,
            );
            expect(
              find.descendant(
                of: account,
                matching: find.byType(TokenAccountAvatar),
              ),
              findsOneWidget,
            );
            expectFixedAddress(tester, 'Authority');
          } else {
            final dropdown = tester.widget<DropdownMenu<TokenAccountAddress>>(
              find.descendant(
                of: field,
                matching: find.byType(DropdownMenu<TokenAccountAddress>),
              ),
            );
            expect(dropdown.initialSelection, source.address);
            expect(
              dropdown.dropdownMenuEntries.map((entry) => entry.value),
              unorderedEquals(token.accounts.map((account) => account.address)),
            );
          }
          expect(find.textContaining('Available: 20,000 EX'), findsOneWidget);
          await tester.enterText(find.byType(TextFormField).last, '3.21');
          await tester.tap(find.text('Add'));
          await tester.pumpAndSettle();
          expect(router.state.uri.path, '/transactions/create');
          expect(
            container
                .read(transactionCreationViewModelProvider)
                .requireValue!
                .instructions,
            [
              InstructionDraft.burnChecked(
                tokenProgram: source.program,
                account: source.address,
                mint: source.mint,
                authority: first,
                amount: TokenAmount(BigInt.from(321)),
                decimals: token.mintAccount.decimals,
              ),
            ],
          );
          expect(signer.requests, isEmpty);
          expect(sender.transactions, isEmpty);
        },
      );
    }

    testWidgets(
      'Close can burn the remaining tokens and requires approval at $width',
      (tester) async {
        final token = exampleToken();
        final source = token.accounts.first;
        final holdings = _Holdings([token]);
        addTearDown(holdings.changes.close);
        final chain = _ReviewAccounts([token]);
        await openTokens(
          tester,
          width,
          holdings: holdings,
          accounts: chain,
          mintReader: chain.mintReader,
        );
        container
            .read(routerProvider)
            .go(
              TokenAccountCloseRoute(account: source.address.value.toBase58())
                  .location,
            );
        await tester.pumpAndSettle();
        expect(find.text('Token destination *'), findsOneWidget);
        final recipient = token.accounts.last.address.value.toBase58();
        await tester.enterText(find.byType(TextFormField).first, recipient);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Burn checked'));
        await tester.pumpAndSettle();
        expect(find.text('Token destination *'), findsNothing);
        expect(find.text('SOL destination *'), findsOneWidget);
        expect(find.textContaining('irreversible'), findsOneWidget);
        await tester.tap(find.text('Transfer checked'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(TextFormField, recipient), findsOneWidget);
        await tester.tap(find.text('Burn checked'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        final instructions = container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions;
        expect(instructions, [
          InstructionDraft.burnChecked(
            tokenProgram: source.program,
            account: source.address,
            mint: source.mint,
            authority: first,
            amount: source.amount,
            decimals: token.mintAccount.decimals,
          ),
          InstructionDraft.closeAccount(
            tokenProgram: source.program,
            account: source.address,
            destination: first,
            owner: first,
          ),
        ]);
        final tile = find.widgetWithText(ListTile, 'Burn checked');
        expectInstructionAvatars(tester, tile, [source.address.value]);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.widgetWithText(TextFormField, '20000'), findsOneWidget);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, 'Close account'));
        await tester.pumpAndSettle();
        expect(find.text('Remaining tokens'), findsNothing);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(
          container
              .read(transactionCreationViewModelProvider)
              .requireValue!
              .instructions,
          instructions,
        );
        await tester.tap(find.text('Review'));
        await tester.pumpAndSettle();
        await tester.tap(tile);
        await tester.pumpAndSettle();
        final dialog = find.byType(TransactionReviewInstructionDialog);
        expect(
          tester
              .widgetList<TransactionWalletAddress>(
                find.descendant(
                  of: dialog,
                  matching: find.byType(TransactionWalletAddress),
                ),
              )
              .map((field) => (field.label, field.address)),
          [
            ('Account', source.address.value),
            ('Mint', source.mint.value),
            ('Authority', first),
          ],
        );
        await tester.tap(
          find.descendant(of: dialog, matching: find.text('Close')),
        );
        await tester.pumpAndSettle();
        final review = container.read(
          transactionReviewViewModelProvider.notifier,
        );
        await review.submit();
        expect(signer.requests, isEmpty);
        final sign = find.text('Sign & send');
        await tester.ensureVisible(sign);
        await tester.tap(sign);
        await tester.pumpAndSettle();
        final confirmation = find.widgetWithText(AlertDialog, 'Burn tokens?');
        expect(confirmation, findsOneWidget);
        expect(
          find.descendant(
            of: confirmation,
            matching: find.text('20,000 EX', findRichText: true),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: confirmation,
            matching: find.text(source.mint.value.toBase58()),
          ),
          findsOneWidget,
        );
        expect(signer.requests, isEmpty);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(sender.transactions, isEmpty);
        expect(signer.requests, isEmpty);
        await tester.tap(sign);
        await tester.pumpAndSettle();
        simulator.preBalances = [Lamports(BigInt.from(2000000000))];
        await tester.tap(find.text('Burn & send'));
        await tester.pumpAndSettle();
        expect(find.text('Review changes'), findsOneWidget);
        expect(signer.requests, isEmpty);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        await tester.tap(sign);
        await tester.pumpAndSettle();
        expect(confirmation, findsOneWidget);
        await tester.tap(find.text('Burn & send'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(signer.requests, hasLength(1));
        expect(sender.transactions, hasLength(1));
        tracker.updates.add(const TransactionSubmissionStatus.expired());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Close transfers all tokens to an existing token account at $width',
      (tester) async {
        final token = exampleToken();
        final source = token.accounts.first;
        final recipient = token.accounts.last;
        final holdings = _Holdings([token]);
        addTearDown(holdings.changes.close);
        final chain = _ReviewAccounts([token]);
        await openTokens(
          tester,
          width,
          holdings: holdings,
          accounts: chain,
          mintReader: chain.mintReader,
        );
        final router = container.read(routerProvider);
        router.go('/tokens/account/${source.address.value.toBase58()}');
        await tester.pumpAndSettle();
        final page = find.byType(TokenAccountDetailView);
        if (width == 390) {
          await tester.tap(
            find.descendant(of: page, matching: find.byIcon(Icons.more_horiz)),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(ListTile, 'Close'));
        } else {
          await tester.tap(
            find.descendant(of: page, matching: find.text('Close')),
          );
        }
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        expect(fields, findsNWidgets(2));
        expect(find.text('Token destination *'), findsOneWidget);
        expect(find.text('SOL destination *'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(CloseAccountInstructionEditView),
            matching: find.text('20,000 EX', findRichText: true),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: fields.first,
            matching: find.byIcon(Icons.qr_code_scanner),
          ),
          findsOneWidget,
        );
        await tester.enterText(fields.first, source.address.value.toBase58());
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Enter a different, unfrozen'),
          findsOneWidget,
        );
        expect(
          find.textContaining('other than the account being closed'),
          findsNothing,
        );
        await tester.tap(
          find.descendant(of: fields.first, matching: find.byIcon(Icons.clear)),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: fields.first,
            matching: find.byIcon(Icons.qr_code_scanner),
          ),
        );
        await tester.pumpAndSettle();
        tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
          BarcodeCapture(
            barcodes: [
              Barcode(
                format: BarcodeFormat.qrCode,
                rawValue: recipient.address.value.toBase58(),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(TextFormField, first.toBase58()),
          findsOneWidget,
        );
        await tester.enterText(fields.last, second.toBase58());
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/transactions/create');
        final provider = transactionCreationViewModelProvider;
        final transfer = InstructionDraft.transferChecked(
          tokenProgram: source.program,
          source: source.address,
          mint: source.mint,
          destination: recipient.address,
          authority: first,
          amount: source.amount,
          decimals: token.mintAccount.decimals,
        );
        final close = InstructionDraft.closeAccount(
          tokenProgram: source.program,
          account: source.address,
          destination: second,
          owner: first,
        );
        expect(container.read(provider).requireValue!.instructions, [
          transfer,
          close,
        ]);
        expectCloseSubtitle(tester, source);
        await tester.tap(find.widgetWithText(ListTile, 'Close account'));
        await tester.pumpAndSettle();
        expect(find.text('Token destination *'), findsNothing);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(container.read(provider).requireValue!.instructions, [
          transfer,
          close,
        ]);
        expect(sender.transactions, isEmpty);
      },
    );

    testWidgets(
      'Close creates the ATA and transfers only the remaining Token-2022 amount at $width',
      (tester) async {
        final token = holding(10, TokenProgram.token2022, 2);
        final source = token.accounts.first;
        final holdings = _Holdings([token]);
        addTearDown(holdings.changes.close);
        final chain = _ReviewAccounts([token]);
        await openHistory(
          tester,
          width,
          holdings: holdings,
          accounts: chain,
          mintReader: chain.mintReader,
        );
        final recipient = TokenAccountAddress(address(51));
        associatedAddressDeriver.addresses[(
              second,
              source.mint,
              source.program,
            )] =
            recipient;
        await tester.tap(find.byTooltip('Create transaction'));
        await tester.pumpAndSettle();
        final provider = transactionCreationViewModelProvider;
        final draft = container.read(provider.notifier);
        final earlier = TransferCheckedInstructionDraft(
          tokenProgram: source.program,
          source: source.address,
          mint: source.mint,
          destination: token.accounts.last.address,
          authority: first,
          amount: TokenAmount(BigInt.from(500000)),
          decimals: token.mintAccount.decimals,
        );
        draft.save(earlier);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add instruction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Close account'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byType(DropdownMenuFormField<TokenAccountAddress>),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(source.address.value.toBase58()).hitTestable().last,
        );
        await tester.pumpAndSettle();
        expect(find.text('15,000'), findsOneWidget);
        final field = find.widgetWithText(TextFormField, 'Token destination *');
        await tester.tap(field);
        await tester.pumpAndSettle();
        final option = find.widgetWithText(
          InstructionWalletTile,
          second.toBase58(),
        );
        await tester.tap(option);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Create idempotent will be added'),
          findsOneWidget,
        );
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        final creation = InstructionDraft.createIdempotent(
          funder: first,
          wallet: second,
          mint: source.mint,
          tokenProgram: source.program,
        );
        final transfer = earlier.copyWith(
          destination: recipient,
          amount: TokenAmount(BigInt.from(1500000)),
        );
        final close = InstructionDraft.closeAccount(
          tokenProgram: source.program,
          account: source.address,
          destination: first,
          owner: first,
        );
        expect(container.read(provider).requireValue!.instructions, [
          earlier,
          creation,
          transfer,
          close,
        ]);
        draft.remove(2);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, 'Close account'));
        await tester.pumpAndSettle();
        await tester.enterText(field, second.toBase58());
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Create idempotent will be added'),
          findsNothing,
        );
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(container.read(provider).requireValue!.instructions, [
          earlier,
          creation,
          transfer,
          close,
        ]);
      },
    );

    testWidgets(
      'Add Close account checks preceding transfers and authority at $width',
      (tester) async {
        final token = holding(10, TokenProgram.token2022, 2);
        final source = token.accounts.first;
        final excluded = token.accounts.last.copyWith(closeAuthority: second);
        final holdings = _Holdings([
          token.copyWith(accounts: [source, excluded]),
        ]);
        addTearDown(holdings.changes.close);
        final chain = _ReviewAccounts(holdings.holdings);
        await openHistory(
          tester,
          width,
          holdings: holdings,
          accounts: chain,
          mintReader: chain.mintReader,
        );
        await tester.tap(find.byTooltip('Create transaction'));
        await tester.pumpAndSettle();
        final provider = transactionCreationViewModelProvider;
        final draft = container.read(provider.notifier);
        draft.save(
          InstructionDraft.transferChecked(
            tokenProgram: source.program,
            source: source.address,
            mint: source.mint,
            destination: excluded.address,
            authority: first,
            amount: source.amount,
            decimals: token.mintAccount.decimals,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add instruction'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Close account'));
        await tester.pumpAndSettle();
        final field = find.byType(DropdownMenuFormField<TokenAccountAddress>);
        await tester.tap(field);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(MenuItemButton),
            matching: find.text(excluded.address.value.toBase58()),
          ),
          findsNothing,
        );
        await tester.tap(
          find.text(source.address.value.toBase58()).hitTestable().last,
        );
        await tester.pumpAndSettle();
        expect(find.text('Token destination *'), findsNothing);
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(
          container.read(provider).requireValue!.instructions.last,
          InstructionDraft.closeAccount(
            tokenProgram: source.program,
            account: source.address,
            destination: first,
            owner: first,
          ),
        );
        draft.reorder(1, 0);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, 'Close account'));
        await tester.pumpAndSettle();
        expect(
          find.text('Token destination *'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<TextButton>(find.widgetWithText(TextButton, 'Save'))
              .enabled,
          isFalse,
        );
      },
    );

    testWidgets('Send from a non-ATA keeps that source at $width', (
      tester,
    ) async {
      final token = exampleToken();
      final source = token.accounts.first;
      final mint = token.mintAccount;
      final holdings = _Holdings([token]);
      addTearDown(holdings.changes.close);
      final chain = _ReviewAccounts(holdings.holdings);
      await openTokens(
        tester,
        width,
        holdings: holdings,
        accounts: chain,
        mintReader: chain.mintReader,
      );
      final router = container.read(routerProvider);
      final sourceAddress = source.address.value.toBase58();
      router.go('/tokens/account/$sourceAddress');
      await tester.pumpAndSettle();
      final page = find.byType(TokenAccountDetailView);
      await tester.tap(
        find.descendant(of: page, matching: find.text('Send')),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.queryParameters, {
        'mint': mint.address.value.toBase58(),
        'source': sourceAddress,
      });
      expect(
        find.widgetWithText(
          DropdownMenuFormField<TokenAccountAddress>,
          sourceAddress,
        ),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(DropdownMenuFormField<MintAccountAddress?>, 'EX'),
        findsOneWidget,
      );
      final recipient = (second, mint.address, mint.program);
      associatedAddressDeriver.addresses[recipient] = TokenAccountAddress(
        address(50),
      );
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, second.toBase58());
      await tester.pumpAndSettle();
      await tester.enterText(fields.last, '1.25');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/transactions/create');
      final draft = container
          .read(transactionCreationViewModelProvider)
          .requireValue!;
      final transfer =
          draft.instructions.last as TransferCheckedInstructionDraft;
      expect(transfer.source, source.address);
      expect(transfer.mint, mint.address);
    });

    testWidgets(
      'Transfer checked groups NFTs and fixes their source and amount at $width',
      (tester) async {
        final reader = _NftReader();
        addTearDown(reader.changes.close);
        final holdings = _Holdings([exampleToken()]);
        addTearDown(holdings.changes.close);
        final mint = address(60);
        final standard = testToken2022NftStandard(
          mint: mint,
          owner: first,
        ) as Token2022NftStandard;
        final source = standard.tokenAccount;
        final asset = Nft(
          id: NftAssetId(mint),
          name: const TokenName('Genesis'),
          symbol: const TokenSymbol('GEN'),
          ownership: NftOwnership(owner: first),
          standard: standard,
        );
        final excluded = [
          asset.copyWith(
            id: NftAssetId(address(64)),
            name: const TokenName('Frozen'),
            standard: testToken2022NftStandard(mint: address(64), owner: first),
            ownership: NftOwnership(owner: first, frozen: true),
          ),
          asset.copyWith(
            id: NftAssetId(address(65)),
            name: const TokenName('Core'),
            standard: const NftStandard.core(),
          ),
        ];
        await openTokens(
          tester,
          width,
          holdings: holdings,
          nftReader: reader,
          accounts: _ReviewAccounts(holdings.holdings),
        );
        final router = container.read(routerProvider);
        router.go(const TransactionCreationRoute().location);
        await tester.pumpAndSettle();
        final ata = TokenAccountAddress(address(62));
        final associated = (second, source.mint, source.program);
        associatedAddressDeriver.addresses[associated] = ata;
        final mintField = find.byType(
          DropdownMenuFormField<MintAccountAddress?>,
        );
        final input = find.byType(TextFormField);
        final add = find.widgetWithText(TextButton, 'Add');

        Future<void> openTransfer() async {
          await tester.tap(find.text('Add instruction'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Transfer checked').hitTestable().last);
          await tester.pumpAndSettle();
          // A pending NFT read must not block a fungible selection.
          expect(mintField, findsOneWidget);
          reader.changes.add([asset, ...excluded]);
          await tester.pumpAndSettle();
          await tester.tap(mintField);
          await tester.pumpAndSettle();
        }

        await openTransfer();
        expect(find.text('Fungible').hitTestable(), findsOneWidget);
        expect(find.text('Non-fungible').hitTestable(), findsOneWidget);
        expect(find.text('Frozen'), findsNothing);
        expect(find.text('Core'), findsNothing);
        final entry = find.ancestor(
          of: find.text('Genesis').hitTestable(),
          matching: find.byType(MenuItemButton),
        );
        expect(
          find.descendant(of: entry, matching: find.byType(NftAvatar)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: entry, matching: find.text(mint.toBase58())),
          findsOneWidget,
        );
        void expectAlignedHeadings() {
          final avatar = find.descendant(
            of: entry,
            matching: find.byType(NftAvatar),
          );
          for (final heading in ['Fungible', 'Non-fungible']) {
            expect(
              tester.getTopLeft(find.text(heading).hitTestable()).dx,
              tester.getTopLeft(avatar).dx,
            );
          }
        }

        expectAlignedHeadings();
        await tester.tap(entry);
        await tester.pumpAndSettle();
        await tester.tap(mintField);
        await tester.pumpAndSettle();
        expectAlignedHeadings();
        await tester.tap(find.text('EX').hitTestable().last);
        await tester.pumpAndSettle();
        expect(input, findsNWidgets(2));
        expect(tester.widget<TextFormField>(input.last).initialValue, isEmpty);
        await tester.tap(mintField);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Genesis').hitTestable().last);
        await tester.pumpAndSettle();
        expect(
          find.byType(DropdownMenuFormField<TokenAccountAddress>),
          findsNothing,
        );
        expect(
          find.widgetWithText(
            TransactionWalletAddress,
            source.address.value.toBase58(),
          ),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(
            DropdownMenuFormField<MintAccountAddress?>,
            'Genesis',
          ),
          findsOneWidget,
        );
        expect(find.byType(NftAvatar), findsWidgets);
        expect(input, findsOneWidget);
        expect(
          tester.widget<TokenAmountLabel>(find.byType(TokenAmountLabel)).amount,
          '1',
        );
        await tester.enterText(input, second.toBase58());
        await tester.pumpAndSettle();
        expect(find.text(ata.value.toBase58()), findsOneWidget);
        reader.changes.add([
          asset.copyWith(ownership: NftOwnership(owner: second)),
        ]);
        await tester.pumpAndSettle();
        expect(tester.widget<TextButton>(add).onPressed, isNull);
        reader.changes.add([asset]);
        await tester.pumpAndSettle();
        expect(find.text(second.toBase58()), findsWidgets);
        await tester.tap(add);
        await tester.pumpAndSettle();
        final instructions = container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions;
        expect(instructions, [
          InstructionDraft.createIdempotent(
            funder: first,
            wallet: second,
            mint: source.mint,
            tokenProgram: source.program,
          ),
          InstructionDraft.transferChecked(
            source: source.address,
            mint: source.mint,
            authority: first,
            destination: ata,
            amount: TokenAmount(BigInt.one),
            decimals: TokenDecimals(0),
            tokenProgram: TokenProgram.token2022,
          ),
        ]);
        expect(find.text('1 GEN'), findsOneWidget);
        await tester.tap(find.text('Transfer checked'));
        await tester.pump();
        await tester.pump();
        reader.changes.add([asset]);
        await tester.pumpAndSettle();
        expect(find.byType(NftSendView), findsOneWidget);
        expect(
          find.widgetWithText(TextFormField, ata.value.toBase58()),
          findsOneWidget,
        );
        await tester.tap(
          width == 390 ? find.byTooltip('Close') : find.text('Cancel'),
        );
        await tester.pumpAndSettle();
        await openTransfer();
        expect(find.text('Genesis'), findsNothing);
        expect(find.text('EX').hitTestable(), findsOneWidget);
        expect(sender.transactions, isEmpty);
      },
    );

    testWidgets(
      'Add instruction selects only available Core assets at $width',
      (tester) async {
        final reader = _NftReader();
        addTearDown(reader.changes.close);
        final collection = address(62);
        final asset = Nft(
          id: NftAssetId(address(60)),
          name: const TokenName('Aurora'),
          ownership: NftOwnership(owner: first),
          standard: const NftStandard.core(),
          grouping: [
            NftGrouping(
              groupKey: NftGroupKey.collection,
              groupValue: collection,
            ),
          ],
        );
        final unavailable = [
          asset.copyWith(
            id: NftAssetId(address(61)),
            name: const TokenName('Frozen'),
            ownership: NftOwnership(owner: first, frozen: true),
          ),
          asset.copyWith(
            id: NftAssetId(address(63)),
            name: const TokenName('Other owner'),
            ownership: NftOwnership(owner: second),
          ),
          asset.copyWith(
            id: NftAssetId(address(64)),
            name: const TokenName('SPL'),
            standard: testToken2022NftStandard(mint: address(64), owner: first),
          ),
        ];
        await openTokens(
          tester,
          width,
          nftReader: reader,
          accounts: _ReviewAccounts([]),
        );
        final router = container.read(routerProvider);
        router.go(const TransactionCreationRoute().location);
        await tester.pumpAndSettle();
        final provider = transactionCreationViewModelProvider;
        const memo = InstructionDraft.memo(memo: TransactionMemo('Gift'));
        container.read(provider.notifier).save(memo);
        await tester.pumpAndSettle();
        Future<void> openTransfer() async {
          await tester.tap(find.text('Add instruction'));
          await tester.pumpAndSettle();
          if (width < 600) {
            await tester.drag(find.byType(BottomSheet), const Offset(0, -300));
            await tester.pumpAndSettle();
          }
          expect(find.text('Metaplex Core'), findsWidgets);
          await tester.tap(
            find
                .widgetWithText(
                  width < 600 ? ListTile : MenuItemButton,
                  'Transfer V1',
                )
                .hitTestable(),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pump();
          reader.changes.add([asset, ...unavailable]);
          await tester.pumpAndSettle();
          expect(
            router.state.uri.path,
            '/transactions/create/mpl-core-transfer-v1',
          );
        }

        await openTransfer();
        final add = find.widgetWithText(TextButton, 'Add');
        expect(tester.widget<TextButton>(add).onPressed, isNull);
        final selector = find.byType(DropdownMenuFormField<NftAssetId>);
        await tester.tap(selector);
        await tester.pumpAndSettle();
        expect(find.text('Frozen'), findsNothing);
        expect(find.text('Other owner'), findsNothing);
        expect(find.text('SPL'), findsNothing);
        await tester.tap(find.text('Aurora').hitTestable().last);
        await tester.pumpAndSettle();
        expect(find.text(collection.toBase58()), findsOneWidget);
        final input = find.byType(TextFormField);
        await tester.enterText(input, second.toBase58());
        await tester.pumpAndSettle();
        for (final size in [width == 390 ? 1200.0 : 390.0, width]) {
          tester.view.physicalSize = Size(size, 844);
          await tester.pumpAndSettle();
          expect(
            find.widgetWithText(DropdownMenuFormField<NftAssetId>, 'Aurora'),
            findsOneWidget,
          );
          expect(
            find.widgetWithText(TextFormField, second.toBase58()),
            findsOneWidget,
          );
        }
        await tester.tap(add);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/transactions/create');
        expect(container.read(provider).requireValue!.instructions, [
          memo,
          InstructionDraft.mplCoreTransferV1(
            asset: asset.id,
            collection: collection,
            payer: first,
            authority: first,
            newOwner: second,
          ),
        ]);
        final tile = find.widgetWithText(ListTile, 'Transfer V1');
        final trailing = tester.widget<ListTile>(tile).trailing!;
        expect(
          find.descendant(
            of: find.byWidget(trailing),
            matching: find.byType(Text),
          ),
          findsNothing,
        );
        await openTransfer();
        expect(
          find.text('No Metaplex Core NFTs available to send.'),
          findsOneWidget,
        );
        expect(tester.widget<TextButton>(add).onPressed, isNull);
        expect(sender.transactions, isEmpty);
      },
    );

    testWidgets(
      'Send a Core NFT directly to a wallet and edit its new owner at $width',
      (tester) async {
        final reader = _NftReader();
        addTearDown(reader.changes.close);
        final collection = width == 390 ? null : address(61);
        final direct = width == 390;
        final image = NetworkImage(
          direct
              ? 'https://example.test/aurora.png'
              : 'https://example.test/iris.png',
        );
        final artwork = ImageInfo(
          image: (await tester.runAsync(createTestImage))!,
        );
        imageCache.putIfAbsent(
          image,
          () => OneFrameImageStreamCompleter(Future.value(artwork)),
        );
        addTearDown(() => imageCache.evict(image));
        final asset = Nft(
          id: NftAssetId(address(60)),
          name: const TokenName('Aurora'),
          symbol: TokenSymbol(direct ? '  AUR  ' : '  '),
          image: direct ? TokenImageUri(Uri.parse(image.url)) : null,
          uri: TokenMetadataUri.tryParse('https://example.test/core.json'),
          ownership: NftOwnership(owner: first),
          standard: const NftStandard.core(),
          grouping: [
            if (collection != null)
              NftGrouping(
                groupKey: NftGroupKey.collection,
                groupValue: collection,
              ),
          ],
        );
        final accounts = _ReviewAccounts([]);
        accounts.accounts[second] = Account.system(
          SystemAccount(
            address: second,
            lamports: Lamports(BigInt.one),
            data: AccountData(Uint8List(0)),
          ),
        );
        final recent = address(42);
        await openTokens(
          tester,
          width,
          nftReader: reader,
          accounts: accounts,
          offchainReader: _CoreMetadataReader(),
        );
        history.entries.add(recent);
        final router = container.read(routerProvider);
        final provider = transactionCreationViewModelProvider;
        final detail = NftDetailRoute(assetId: asset.id.value.toBase58());
        router.go(detail.location);
        await tester.pump();
        await tester.pump();
        reader.changes.add([asset]);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(NftDetailView),
            matching: find.text('Send'),
          ),
        );
        await tester.pumpAndSettle();
        final dialog = find.byType(MplCoreTransferV1InstructionEditView);
        Finder field(String value) =>
            find.descendant(of: dialog, matching: find.text(value));
        final input = find.descendant(
          of: dialog,
          matching: find.byType(TextFormField),
        );
        expect(field('Aurora'), findsOneWidget);
        expect(field(asset.id.value.toBase58()), findsOneWidget);
        expect(
          field('Collection'),
          collection == null ? findsNothing : findsOneWidget,
        );
        if (collection != null) {
          expect(field(collection.toBase58()), findsOneWidget);
        }
        expect(field('Payer'), findsOneWidget);
        expect(field('Authority'), findsOneWidget);
        expect(field('New owner *'), findsOneWidget);
        expect(field('Mint'), findsNothing);
        expect(input, findsOneWidget);
        expect(find.byTooltip('Scan new owner address'), findsOneWidget);
        await tester.tap(input);
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey(recent)), findsOneWidget);
        expect(find.byKey(ValueKey(second)), findsOneWidget);
        await tester.tap(find.byKey(ValueKey(second)));
        await tester.pumpAndSettle();
        reader.changes.add([
          asset.copyWith(name: const TokenName('Aurora #1')),
        ]);
        await tester.pumpAndSettle();
        expect(field('Aurora #1'), findsOneWidget);
        expect(field(second.toBase58()), findsOneWidget);
        await tester.tap(field('Add'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/transactions/create');
        final transfer = MplCoreTransferV1InstructionDraft(
          asset: asset.id,
          collection: collection,
          payer: first,
          authority: first,
          newOwner: second,
        );
        expect(container.read(provider).requireValue!.instructions, [transfer]);
        void expectAssetImage(Finder parent) {
          final artwork = find.descendant(
            of: parent,
            matching: find.byType(NftArtwork),
          );
          expect(tester.widget<NftArtwork>(artwork).nft.id, asset.id);
          expect(
            find.descendant(of: artwork, matching: find.image(image)),
            findsOneWidget,
          );
        }

        void expectTransferTile(AccountAddress recipient) {
          final tile = tester.widget<ListTile>(
            find.widgetWithText(ListTile, 'Transfer V1'),
          );
          final subtitle = find.byWidget(tile.subtitle!);
          expectAssetImage(subtitle);
          final destination = find.descendant(
            of: subtitle,
            matching: find.byType(AccountAddressAvatar),
          );
          expect(
            tester.widget<AccountAddressAvatar>(destination).address,
            recipient,
          );
          expect(
            find.descendant(
              of: find.byWidget(tile.trailing!),
              matching: find.text(direct ? 'AUR' : 'IRIS'),
            ),
            findsOneWidget,
          );
        }

        expectTransferTile(second);
        await tester.tap(find.text('Transfer V1'));
        await tester.pumpAndSettle();
        expect(field(second.toBase58()), findsOneWidget);
        await tester.tap(find.byTooltip('Clear new owner'));
        await tester.pumpAndSettle();
        await tester.enterText(input, recent.toBase58());
        await tester.pumpAndSettle();
        expect(find.textContaining('Wallet not found'), findsOneWidget);
        await tester.tap(field('Save'));
        await tester.pumpAndSettle();
        final updated = transfer.copyWith(newOwner: recent);
        expect(container.read(provider).requireValue!.instructions, [updated]);
        await tester.tap(find.text('Review'));
        await tester.pumpAndSettle();
        expect(builder.drafts.last.instructions, [updated]);
        expectTransferTile(recent);
        await tester.tap(find.text('Transfer V1'));
        await tester.pumpAndSettle();
        expectAssetImage(find.byType(AlertDialog));
        expect(find.text('New owner'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(recent.toBase58()),
          ),
          findsOneWidget,
        );
        expect(sender.transactions, isEmpty);
      },
    );

    testWidgets(
      'Send NFT fixes the source and amount through creation and editing at $width',
      (tester) async {
        final reader = _NftReader();
        addTearDown(reader.changes.close);
        final mint = address(60);
        final standard = testToken2022NftStandard(
          mint: mint,
          owner: first,
        ) as Token2022NftStandard;
        final source = standard.tokenAccount;
        final asset = Nft(
          id: NftAssetId(mint),
          name: const TokenName('Genesis'),
          symbol: const TokenSymbol('GEN'),
          ownership: NftOwnership(owner: first),
          standard: standard,
        );
        final recipient = source.copyWith(
          address: TokenAccountAddress(address(61)),
          owner: second,
          amount: TokenAmount(BigInt.zero),
        );
        final accounts = _ReviewAccounts([]);
        accounts.accounts[recipient.address.value] = Account.data(
          DataAccount.token(recipient),
        );
        await openTokens(tester, width, nftReader: reader, accounts: accounts);
        final router = container.read(routerProvider);
        final provider = transactionCreationViewModelProvider;
        final detail = NftDetailRoute(assetId: mint.toBase58()).location;
        final ata = TokenAccountAddress(address(62));
        final associated = (second, source.mint, source.program);
        associatedAddressDeriver.addresses[associated] = ata;
        router.go(detail);
        await tester.pump();
        await tester.pump();
        reader.changes.add([asset]);
        await tester.pumpAndSettle();
        final send = find.descendant(
          of: find.byType(NftDetailView),
          matching: find.text('Send'),
        );
        await tester.tap(send);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '$detail/send');
        expect(
          find.byType(TransactionCreationView, skipOffstage: false),
          findsNothing,
        );
        expect(find.byType(NftSendView), findsOneWidget);
        await tester.tap(
          width < 600 ? find.byTooltip('Close') : find.text('Cancel'),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, detail);
        expect(container.read(provider.exists), isFalse);

        await tester.tap(send);
        await tester.pumpAndSettle();
        final dialog = find.byType(NftSendView);
        Finder field(String value) =>
            find.descendant(of: dialog, matching: find.text(value));
        expect(field('Genesis'), findsOneWidget);
        expect(field(mint.toBase58()), findsOneWidget);
        expect(field(source.address.value.toBase58()), findsOneWidget);
        final input = find.descendant(
          of: dialog,
          matching: find.byType(TextFormField),
        );
        expect(input, findsOneWidget);
        expect(find.byTooltip('Scan destination address'), findsOneWidget);
        await tester.enterText(input, source.address.value.toBase58());
        await tester.pumpAndSettle();
        await tester.tap(field('Add'));
        await tester.pumpAndSettle();
        expect(container.read(provider).requireValue!.instructions, isEmpty);
        await tester.enterText(input, second.toBase58());
        await tester.pumpAndSettle();
        reader.changes.add([
          asset.copyWith(name: const TokenName('Genesis #1')),
        ]);
        await tester.pumpAndSettle();
        expect(field('Genesis #1'), findsOneWidget);
        for (final nextWidth in [width == 390 ? 1200.0 : 390.0, width]) {
          tester.view.physicalSize = Size(nextWidth, 844);
          await tester.pumpAndSettle();
          expect(
            find.byType(AlertDialog),
            nextWidth < 600 ? findsNothing : findsOneWidget,
          );
          expect(field(second.toBase58()), findsOneWidget);
          expect(field(ata.value.toBase58()), findsOneWidget);
        }
        await tester.tap(field('Add'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/transactions/create');
        expect(find.byType(TransactionCreationView), findsOneWidget);
        final creation = InstructionDraft.createIdempotent(
          funder: first,
          wallet: second,
          mint: source.mint,
          tokenProgram: source.program,
        );
        final transfer = TransferCheckedInstructionDraft(
          source: source.address,
          mint: source.mint,
          destination: ata,
          tokenProgram: source.program,
          authority: first,
          amount: TokenAmount(BigInt.one),
          decimals: TokenDecimals(0),
        );
        expect(container.read(provider).requireValue!.instructions, [
          creation,
          transfer,
        ]);
        expect(find.text('1 GEN'), findsOneWidget);
        await tester.tap(find.text('Transfer checked'));
        await tester.pumpAndSettle();
        expect(field(ata.value.toBase58()), findsOneWidget);
        expect(input, findsOneWidget);
        await tester.enterText(input, recipient.address.value.toBase58());
        await tester.pumpAndSettle();
        await tester.tap(field('Save'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/transactions/create');
        expect(container.read(provider).requireValue!.instructions, [
          creation,
          transfer.copyWith(destination: recipient.address),
        ]);
        expect(sender.transactions, isEmpty);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, detail);
        expect(dialog, findsNothing);
      },
    );

    testWidgets(
      'Send token prefills its ATA and preserves both instructions at $width',
      (tester) async {
        final token = exampleToken();
        final mint = token.mintAccount;
        final holdings = _Holdings([
          holding(20, TokenProgram.token2022, 6),
          token,
        ]);
        addTearDown(holdings.changes.close);
        final accounts = _ReviewAccounts(holdings.holdings);
        await openTokens(tester, width, holdings: holdings, accounts: accounts);
        final router = container.read(routerProvider);
        final provider = transactionCreationViewModelProvider;
        final ata = TokenAccountAddress(address(50));
        final recipient = (second, mint.address, mint.program);
        associatedAddressDeriver.addresses[recipient] = ata;
        await tester.tap(find.text('Example token'));
        await tester.pumpAndSettle();
        final detail = router.state.uri;
        final send = find.descendant(
          of: find.byType(TokenHoldingDetailView),
          matching: find.text('Send'),
        );
        await tester.tap(send);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/tokens/send');
        expect(router.state.uri.queryParameters, {
          'mint': mint.address.value.toBase58(),
        });
        expect(
          find.byType(TransactionCreationView, skipOffstage: false),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(DropdownMenuFormField<TokenAccountAddress>),
            matching: find.text(token.accounts.last.address.value.toBase58()),
          ),
          findsOneWidget,
        );
        await tester.tap(
          width < 600 ? find.byTooltip('Close') : find.text('Cancel'),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri, detail);
        expect(find.text('Discard'), findsNothing);
        expect(container.read(provider.exists), isFalse);
        await tester.tap(send);
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.first, second.toBase58());
        await tester.pumpAndSettle();
        await tester.enterText(fields.last, '1.25');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(router.state.uri.toString(), '/transactions/create');
        expect(find.byType(TransactionCreationView), findsOneWidget);
        expect(container.read(provider).requireValue!.instructions, [
          InstructionDraft.createIdempotent(
            funder: first,
            wallet: second,
            mint: mint.address,
            tokenProgram: mint.program,
          ),
          InstructionDraft.transferChecked(
            source: token.accounts.last.address,
            mint: mint.address,
            destination: ata,
            tokenProgram: mint.program,
            amount: TokenAmount(BigInt.from(125)),
            decimals: mint.decimals,
            authority: first,
          ),
        ]);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();
        expect(router.state.uri, detail);
        expect(find.byType(TokenHoldingDetailView), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Core rejects invalid wallets and stops sending if ownership changes',
    (tester) async {
      final reader = _NftReader();
      addTearDown(reader.changes.close);
      final asset = Nft(
        id: NftAssetId(address(60)),
        ownership: NftOwnership(owner: first),
        standard: const NftStandard.core(),
      );
      final accounts = _ReviewAccounts([holding(42, TokenProgram.original, 6)]);
      await openTokens(tester, 1200, nftReader: reader, accounts: accounts);
      final router = container.read(routerProvider);
      router.go(NftDetailRoute(assetId: asset.id.value.toBase58()).location);
      await tester.pump();
      await tester.pump();
      reader.changes.add([asset]);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NftDetailView),
          matching: find.text('Send'),
        ),
      );
      await tester.pumpAndSettle();
      final input = find.descendant(
        of: find.byType(NftSendView),
        matching: find.byType(TextFormField),
      );
      final add = find.widgetWithText(TextButton, 'Add');
      for (final invalid in [
        'invalid',
        first.toBase58(),
        address(41).toBase58(), // Off-curve.
        address(42).toBase58(), // Mint account.
      ]) {
        await tester.enterText(input, invalid);
        await tester.pumpAndSettle();
        await tester.tap(add);
        await tester.pumpAndSettle();
        expect(find.text('Enter a different wallet address.'), findsOneWidget);
      }
      await tester.enterText(input, second.toBase58());
      await tester.pumpAndSettle();
      reader.changes.add([
        asset.copyWith(ownership: NftOwnership(owner: second)),
      ]);
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(add).onPressed, isNull);
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        isEmpty,
      );
    },
  );

  testWidgets(
    'Transfer checked accepts an original Metaplex NFT without fungible holdings or a mint snapshot',
    (tester) async {
      final reader = _NftReader();
      addTearDown(reader.changes.close);
      final source = holding(
        60,
        TokenProgram.original,
        0,
      ).accounts.first.copyWith(amount: TokenAmount(BigInt.one));
      final asset = Nft(
        id: NftAssetId(source.mint.value),
        name: const TokenName('First edition'),
        ownership: NftOwnership(owner: first),
        standard: NftStandard.tokenMetadata(
          tokenStandard: TokenMetadataNftKind.nonFungibleEdition,
          tokenAccount: source,
        ),
      );
      final recipient = source.copyWith(
        address: TokenAccountAddress(address(63)),
        owner: second,
        amount: TokenAmount(BigInt.zero),
      );
      final accounts = _ReviewAccounts([]);
      accounts.accounts[recipient.address.value] = Account.data(
        DataAccount.token(recipient),
      );
      await openTokens(tester, 1200, nftReader: reader, accounts: accounts);
      container
          .read(routerProvider)
          .go(const TransactionCreationRoute().location);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer checked'));
      await tester.pump();
      await tester.pump();
      reader.changes.add([asset]);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownMenuFormField<MintAccountAddress?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('First edition').hitTestable().last);
      await tester.pumpAndSettle();
      expect(find.text('Token Program'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField),
        recipient.address.value.toBase58(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        [
          InstructionDraft.transferChecked(
            tokenProgram: TokenProgram.original,
            source: source.address,
            mint: source.mint,
            destination: recipient.address,
            authority: first,
            amount: TokenAmount(BigInt.one),
            decimals: TokenDecimals(0),
          ),
        ],
      );
      expect(sender.transactions, isEmpty);
    },
  );

  testWidgets(
    'Send NFT rechecks ownership and accepts a direct Metaplex destination',
    (tester) async {
      final reader = _NftReader();
      addTearDown(reader.changes.close);
      final source = holding(
        60,
        TokenProgram.original,
        0,
      ).accounts.first.copyWith(amount: TokenAmount(BigInt.one));
      final asset = Nft(
        id: NftAssetId(source.mint.value),
        ownership: NftOwnership(owner: first),
        standard: NftStandard.tokenMetadata(
          tokenStandard: TokenMetadataNftKind.nonFungible,
          tokenAccount: source,
        ),
      );
      final recipient = source.copyWith(
        address: TokenAccountAddress(address(63)),
        owner: second,
        amount: TokenAmount(BigInt.zero),
      );
      final accounts = _ReviewAccounts([]);
      accounts.accounts[recipient.address.value] = Account.data(
        DataAccount.token(recipient),
      );
      await openTokens(tester, 1200, nftReader: reader, accounts: accounts);
      final router = container.read(routerProvider);
      router.go(NftDetailRoute(assetId: source.mint.value.toBase58()).location);
      await tester.pump();
      await tester.pump();
      reader.changes.add([asset]);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NftDetailView),
          matching: find.text('Send'),
        ),
      );
      await tester.pumpAndSettle();
      final input = find.descendant(
        of: find.byType(NftSendView),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(input, recipient.address.value.toBase58());
      await tester.pumpAndSettle();
      reader.changes.add([
        asset.copyWith(ownership: NftOwnership(owner: second)),
      ]);
      await tester.pumpAndSettle();
      final add = find.widgetWithText(TextButton, 'Add');
      expect(tester.widget<TextButton>(add).onPressed, isNull);
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        isEmpty,
      );
      reader.changes.add([asset]);
      await tester.pumpAndSettle();
      await tester.enterText(input, recipient.address.value.toBase58());
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/transactions/create');
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        [
          InstructionDraft.transferChecked(
            source: source.address,
            mint: source.mint,
            destination: recipient.address,
            tokenProgram: TokenProgram.original,
            authority: first,
            amount: TokenAmount(BigInt.one),
            decimals: TokenDecimals(0),
          ),
        ],
      );
      expect(sender.transactions, isEmpty);
    },
  );

  testWidgets(
    'Send waits for an explicit source without falling back to the ATA',
    (tester) async {
      final token = exampleToken();
      final source = token.accounts.first;
      final holdings = _Holdings([
        token.copyWith(accounts: [token.accounts.last]),
      ]);
      addTearDown(holdings.changes.close);
      await openTokens(tester, 1200, holdings: holdings);
      final router = container.read(routerProvider);
      router.go(
        TokenSendRoute(
          mint: source.mint.value.toBase58(),
          source: source.address.value.toBase58(),
        ).location,
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
      holdings.changes.add([token]);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(
          DropdownMenuFormField<TokenAccountAddress>,
          source.address.value.toBase58(),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Send waits for the requested Mint and keeps the selected source on refresh',
    (tester) async {
      final token = holding(20, TokenProgram.token2022, 6);
      final mint = token.mintAccount.address;
      final holdings = _Holdings([exampleToken()]);
      addTearDown(holdings.changes.close);
      await openTokens(tester, 1200, holdings: holdings);
      final router = container.read(routerProvider);
      router.go('/tokens/send?mint=${mint.value.toBase58()}');
      await tester.pumpAndSettle();
      final field = find.byType(DropdownMenuFormField<TokenAccountAddress>);
      expect(find.byType(TextFormField), findsNothing);
      final other = token.accounts.first;
      final ata = token.accounts.last;
      holdings.changes.add([
        token.copyWith(accounts: [other, ata.copyWith(frozen: true)]),
      ]);
      await tester.pumpAndSettle();
      final selected = find.descendant(
        of: field,
        matching: find.text(other.address.value.toBase58()),
      );
      expect(selected, findsOneWidget);
      expect(find.text('Token-2022'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).last, '1.25');
      holdings.changes.add([token]);
      await tester.pumpAndSettle();
      expect(selected, findsOneWidget);
      expect(find.widgetWithText(TextFormField, '1.25'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/tokens');
      expect(
        container.read(transactionCreationViewModelProvider.exists),
        isFalse,
      );
    },
  );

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

  Future<void> openMaxReview(WidgetTester tester) async {
    await openHistory(tester, 390);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    container
        .read(transactionCreationViewModelProvider.notifier)
        .save(
          InstructionDraft.transferSol(
            source: first,
            destination: second,
            amount: const TransferSolAmount.max(),
          ),
        );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'draft and review scroll to the pane edges without desktop scrollbars',
    (tester) async {
      await openMaxReview(tester);
      for (final reviewing in [false, true]) {
        if (reviewing) {
          await tester.tap(find.text('Review'));
          await tester.pumpAndSettle();
        }
        final page = find.byType(
          reviewing ? TransactionReviewView : TransactionCreationView,
        );
        final list = find.descendant(
          of: page,
          matching: find.byType(reviewing ? ListView : ReorderableListView),
        );
        for (final width in [390.0, 720.0, 840.0, 1600.0, 390.0]) {
          tester.view.physicalSize = Size(width, 844);
          await tester.pumpAndSettle();
          expect(
            find.descendant(of: page, matching: find.bySubtype<RawScrollbar>()),
            findsNothing,
          );
          final viewport = tester.getRect(list);
          final heading = tester.getRect(find.text('Instructions'));
          expect(viewport.left, 0);
          expect(heading.left, greaterThanOrEqualTo(16));
          if (width < 840) {
            expect(viewport.right, width);
            expect(viewport.right - heading.right, heading.left);
            if (reviewing) {
              final slot = find.text('Simulation slot');
              expect(tester.getTopLeft(slot).dx, heading.left);
              expect(
                find.descendant(
                  of: list,
                  matching: find.ancestor(
                    of: slot,
                    matching: find.byType(Material),
                  ),
                ),
                findsNothing,
              );
            }
          } else {
            expect(viewport.right - heading.right, 24);
            final side = tester.getRect(
              find
                  .ancestor(
                    of: reviewing
                        ? find.byType(TransactionReviewSummary)
                        : find.text('Fee payer'),
                    matching: find.byType(SingleChildScrollView),
                  )
                  .first,
            );
            if (reviewing) {
              final panel = find
                  .ancestor(
                    of: find.byType(TransactionReviewSummary),
                    matching: find.byType(Material),
                  )
                  .first;
              expect(side.left, viewport.right);
              expect(side.right, width);
              expect(side.right - tester.getRect(panel).right, heading.left);
              expect(
                tester.getTopLeft(find.text('Simulation slot')),
                tester.getTopLeft(panel) + const Offset(16, 16),
              );
            } else {
              expect(side.left, viewport.right);
              expect(
                side.right - tester.getRect(find.text('Fee payer')).right,
                16,
              );
            }
          }
        }
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'places one Sign & send action in the footer or the review summary',
    (tester) async {
      await openMaxReview(tester);
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      final button = find.widgetWithText(FilledButton, 'Sign & send');
      final summary = find.byType(TransactionReviewSummary);
      for (final width in [390.0, 720.0, 840.0, 1600.0, 390.0]) {
        tester.view.physicalSize = Size(width, 500);
        await tester.pumpAndSettle();
        expect(button, findsOneWidget);
        expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
        final bounds = tester.getRect(button);
        expect(bounds.height, 56);
        final panel = tester.getRect(summary);
        if (width < 840) {
          expect(bounds.right, panel.right);
          expect(bounds.bottom, 500 - (width < 600 ? 16 : 24));
          await tester.drag(find.byType(ListView), const Offset(0, -240));
          await tester.pumpAndSettle();
          expect(tester.getRect(button), bounds);
          expect(tester.getRect(summary).top, lessThan(panel.top));
          await tester.drag(find.byType(ListView), const Offset(0, 400));
          await tester.pumpAndSettle();
        } else {
          expect(bounds.bottomRight, panel.bottomRight);
          expect(
            bounds.top,
            tester.getBottomLeft(find.byType(TransactionReviewSettings)).dy +
                24,
          );
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          expect(tester.getRect(button).bottom, lessThanOrEqualTo(500));
        }
      }
      expect(simulator.calls, 2);
    },
  );

  Future<void> openSubmission(WidgetTester tester) async {
    await openMaxReview(tester);
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Sign & send'), findsOneWidget);
  }

  testWidgets(
    'keeps review locked until confirmation then replaces both draft routes',
    (tester) async {
      await openSubmission(tester);
      final pending = Completer<void>();
      simulator.pending = pending;
      final button = find.widgetWithText(FilledButton, 'Sign & send');
      await tester.tap(button);
      await tester.tap(button);
      await tester.pump();
      expect(button, findsNothing);
      expect(find.text('Submitting…'), findsOneWidget);
      expect(find.text('View history'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(TransactionReviewView), findsOneWidget);
      expect(signer.requests, isEmpty);
      pending.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(signer.requests, [
        [first],
      ]);
      expect(sender.transactions.single.bytes, [4]);
      expect(tracker.requests, [
        (sender.signature, BlockHeight(BigInt.from(1200))),
      ]);
      expect(find.byType(TransactionReviewView), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Transaction submitted'), findsOneWidget);
      expect(find.text('Waiting for confirmation'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('View history'), findsNothing);
      expect(find.byType(BackButton), findsNothing);
      expect(find.text('Sign & send'), findsNothing);
      expect(find.text(sender.signature.toBase58()), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(TransactionReviewView), findsOneWidget);
      tracker.updates.add(
        TransactionSubmissionStatus.confirmed(
          TransactionConfirmation(
            slot: Slot(105),
            confirmationStatus: TransactionConfirmationStatus.confirmed,
            err: null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TransactionDetailView), findsOneWidget);
      expect(find.text('Succeeded · Confirmed'), findsOneWidget);
      expect(
        find.byType(TransactionCreationView, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(TransactionReviewView, skipOffstage: false),
        findsNothing,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TransactionCreationFab), findsOneWidget);
      expect(find.byType(TransactionReviewView), findsNothing);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(transactionCreationViewModelProvider)
            .requireValue!
            .instructions,
        isEmpty,
      );
    },
  );

  testWidgets('leaving during tracking recovery ignores a late confirmation', (
    tester,
  ) async {
    await openSubmission(tester);
    await tester.tap(find.text('Sign & send'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tracker.updates.hasListener, isTrue);
    tracker.updates.addError(TimeoutException('offline'));
    await tester.pump();
    await tester.tap(find.text('View history'));
    tracker.updates.add(
      const TransactionSubmissionStatus.confirmed(
        TransactionConfirmation(
          slot: null,
          confirmationStatus: TransactionConfirmationStatus.confirmed,
          err: null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TransactionCreationFab), findsOneWidget);
    expect(container.read(routerProvider).state.uri.path, '/transactions');
    expect(tracker.updates.hasListener, isFalse);
    expect(submittedReader.signatures, isEmpty);
    expect(sender.transactions, hasLength(1));
  });

  for (final width in [390.0, 960.0]) {
    testWidgets(
      'blocks review dialogs during submission and confirmation at $width',
      (tester) async {
        await openSubmission(tester);
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        final instruction = find.descendant(
          of: find.byType(TransactionReviewInstructionTile),
          matching: find.byType(ListTile),
        );
        final logs = find.ancestor(
          of: find.text('Logs'),
          matching: find.bySubtype<OutlinedButton>(),
        );
        expect(tester.widget<ListTile>(instruction).onTap, isNotNull);
        expect(tester.widget<OutlinedButton>(logs).onPressed, isNotNull);

        Future<void> expectDialogsBlocked() async {
          expect(tester.widget<ListTile>(instruction).onTap, isNull);
          expect(tester.widget<OutlinedButton>(logs).onPressed, isNull);
          await tester.ensureVisible(instruction);
          await tester.pump();
          await tester.tap(instruction);
          await tester.pump();
          expect(find.byType(TransactionReviewInstructionDialog), findsNothing);
          await tester.ensureVisible(logs);
          await tester.pump();
          await tester.tap(logs);
          await tester.pump();
          expect(find.text('Simulation logs'), findsNothing);
        }

        final pending = Completer<void>();
        simulator.pending = pending;
        await tester.tap(find.text('Sign & send'));
        await tester.pump();
        expect(find.text('Submitting…'), findsOneWidget);
        await expectDialogsBlocked();
        pending.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Waiting for confirmation'), findsOneWidget);
        await expectDialogsBlocked();

        tracker.updates.add(const TransactionSubmissionStatus.expired());
        await tester.pumpAndSettle();
        expect(tester.widget<ListTile>(instruction).onTap, isNotNull);
        expect(tester.widget<OutlinedButton>(logs).onPressed, isNotNull);
        expect(find.text('View history'), findsOneWidget);
      },
    );

    testWidgets('opens confirmed details before history catches up at $width', (
      tester,
    ) async {
      await openSubmission(tester);
      await tester.tap(find.text('Sign & send'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      tester.view.physicalSize = Size(width, 760);
      await tester.pump();
      expect(find.text('View transaction'), findsNothing);
      tracker.updates.add(
        const TransactionSubmissionStatus.confirmed(
          TransactionConfirmation(
            slot: null,
            confirmationStatus: TransactionConfirmationStatus.confirmed,
            err: null,
          ),
        ),
      );
      await tester.pump();
      expect(tracker.requests, hasLength(1));
      await tester.pumpAndSettle();
      expect(submittedReader.signatures, [sender.signature]);
      expect(find.byType(TransactionDetailView), findsOneWidget);
      expect(find.text('Signature (Transaction ID)'), findsOneWidget);
      expect(find.text(sender.signature.toBase58()), findsOneWidget);
      expect(find.text('Succeeded · Confirmed'), findsOneWidget);
      expect(tracker.updates.hasListener, isFalse);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/transactions');
      expect(find.byType(TransactionReviewView), findsNothing);
      expect(sender.transactions, hasLength(1));
    });
  }

  testWidgets(
    'recalculates Max and waits for explicit approval of the new amount',
    (tester) async {
      await openSubmission(tester);
      tester.view.physicalSize = const Size(960, 844);
      await tester.pumpAndSettle();
      simulator.preBalances = [Lamports(BigInt.from(2000000000))];
      await tester.tap(find.text('Sign & send'));
      await tester.pumpAndSettle();
      expect(find.text('Review changes'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('1.999995 SOL'), findsOneWidget);
      expect(signer.requests, isEmpty);
      expect(sender.transactions, isEmpty);
      await tester.tap(find.text('Sign & send'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(signer.requests, [
        [first],
      ]);
      expect(sender.transactions, hasLength(1));
      tracker.updates.add(const TransactionSubmissionStatus.expired());
      await tester.pumpAndSettle();
      expect(find.textContaining('blockhash expired'), findsOneWidget);
      expect(find.byType(TransactionReviewView), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('View transaction'), findsNothing);
      await tester.tap(find.text('View history'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionCreationFab), findsOneWidget);
    },
  );

  testWidgets(
    'failed recheck returns to the editable draft with the simulation error',
    (tester) async {
      await openSubmission(tester);
      simulator.error = const TransactionExecutionError.transaction(
        'InsufficientFundsForFee',
      );
      await tester.tap(find.text('Sign & send'));
      await tester.pumpAndSettle();
      expect(find.text('Simulation failed'), findsOneWidget);
      expect(find.text('InsufficientFundsForFee'), findsOneWidget);
      expect(find.byType(TransactionReviewView), findsNothing);
      expect(find.text('Max'), findsOneWidget);
      expect(signer.requests, isEmpty);
      expect(sender.transactions, isEmpty);
    },
  );

  testWidgets(
    'canceled authentication stays in review and unknown delivery goes to history',
    (tester) async {
      await openSubmission(tester);
      signer.error = const TransactionSigningCanceled();
      await tester.tap(find.text('Sign & send'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(sender.transactions, isEmpty);
      signer.error = null;
      sender.error = TransactionSendOutcomeUnknown(TimeoutException('offline'));
      await tester.tap(find.text('Sign & send'));
      await tester.pumpAndSettle();
      expect(find.text('Submission status unknown'), findsOneWidget);
      await container
          .read(transactionReviewViewModelProvider.notifier)
          .submit();
      await tester.pump(const Duration(seconds: 5));
      expect(sender.transactions, hasLength(1));
      expect(tracker.requests, isEmpty);
      await tester.tap(find.text('View history'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionCreationFab), findsOneWidget);
    },
  );

  testWidgets(
    'signing and preflight failures leave the review open without retrying',
    (tester) async {
      await openSubmission(tester);
      signer.error = const TransactionSigningKeyNotFound();
      await tester.tap(find.text('Sign & send'));
      await tester.pumpAndSettle();
      expect(find.text('Transaction not sent'), findsOneWidget);
      expect(find.textContaining('signing key'), findsOneWidget);
      expect(sender.transactions, isEmpty);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      signer.error = null;
      sender.error = TransactionPreflightFailed(Exception('preflight'));
      await tester.tap(find.text('Sign & send'));
      await tester.pumpAndSettle();
      expect(find.textContaining('preflight checks'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionReviewView), findsOneWidget);
      expect(sender.transactions, hasLength(1));
      expect(tracker.requests, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Max'), findsOneWidget);
    },
  );

  testWidgets('does not sign a draft requiring another wallet', (tester) async {
    await openMaxReview(tester);
    builder.additionalAccounts.add(
      TransactionAccount(
        pubkey: second,
        signer: true,
        writable: true,
        source: TransactionAccountSource.transaction,
      ),
    );
    simulator.preBalances.add(Lamports(BigInt.zero));
    simulator.postBalances.add(Lamports(BigInt.from(999995000)));
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign & send'));
    await tester.pumpAndSettle();
    expect(find.textContaining('current account cannot sign'), findsOneWidget);
    expect(signer.requests, isEmpty);
    expect(sender.transactions, isEmpty);
  });

  testWidgets(
    'retries tracking without resending and shows finalized execution errors',
    (tester) async {
      await openSubmission(tester);
      await tester.tap(find.text('Sign & send'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      tracker.updates.addError(TimeoutException('offline'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(tracker.requests, hasLength(2));
      expect(sender.transactions, hasLength(1));
      tracker.updates.add(
        TransactionSubmissionStatus.finalized(
          TransactionConfirmation(
            slot: Slot(105),
            confirmationStatus: TransactionConfirmationStatus.finalized,
            err: const TransactionExecutionError.transaction('AccountInUse'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Failed · Finalized'), findsOneWidget);
      expect(find.text('AccountInUse'), findsOneWidget);
      expect(find.byType(TransactionDetailView), findsOneWidget);
    },
  );

  testWidgets(
    'shows message privileges and a newly funded SOL destination in review',
    (tester) async {
      await openHistory(tester, 900);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final source = address(70);
      final authority = address(71);
      container
          .read(transactionCreationViewModelProvider.notifier)
          .save(
            InstructionDraft.transferSol(
              source: source,
              destination: second,
              amount: TransferSolAmount.fixed(Lamports(BigInt.from(500000000))),
            ),
          );
      builder.additionalAccounts.addAll([
        for (final (key, signer, writable) in [
          (source, true, true),
          (authority, true, false),
          (second, false, true),
          (SystemAccount.programId, false, false),
        ])
          TransactionAccount(
            pubkey: key,
            signer: signer,
            writable: writable,
            source: TransactionAccountSource.transaction,
          ),
      ]);
      simulator.preBalances = [
        10000000,
        600000000,
        1,
        0,
        1,
      ].map((value) => Lamports(BigInt.from(value))).toList();
      simulator.postBalances = [
        9995000,
        100000000,
        1,
        500000000,
        1,
      ].map((value) => Lamports(BigInt.from(value))).toList();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      final rows = find.byType(TransactionReviewAccountTile);
      expect(rows, findsNWidgets(5));
      for (final (position, role) in [
        'Fee payer · Signer · Writable',
        'Signer · Writable',
        'Signer · Read-only',
        'Writable',
        'Read-only',
      ].indexed) {
        expect(
          find.descendant(
            of: rows.at(position),
            matching: find.text('#$position · $role'),
          ),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: rows.at(3), matching: find.text('System account')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rows.at(3),
          matching: find.text('+0.5 SOL', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rows.at(1),
          matching: find.text('-0.5 SOL', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rows.first,
          matching: find.text('-0.000005 SOL', findRichText: true),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'reviews the final Max amount and keeps the original draft across layouts',
    (tester) async {
      await openMaxReview(tester);
      final original = container
          .read(transactionCreationViewModelProvider)
          .requireValue!;
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('Review transaction'), findsOneWidget);
      expect(find.text('Simulation succeeded'), findsNothing);
      expect(find.text('102'), findsOneWidget);
      expect(find.text('Estimated network fee'), findsOneWidget);
      expect(findDetailText('5,000 lamports'), findsOneWidget);
      expect(find.text('Fee payer spends'), findsNothing);
      expect(find.text('Fee payer receives'), findsNothing);
      final summary = find.byType(TransactionReviewSummary);
      final settings = find.descendant(
        of: summary,
        matching: find.byType(TransactionReviewSettings),
      );
      expect(
        find.descendant(of: summary, matching: find.byType(Divider)),
        findsNothing,
      );
      final logs = find.descendant(
        of: summary,
        matching: find.text('Logs'),
      );
      final instruction = find.byType(TransactionReviewInstructionTile);
      final card = tester.widget<Card>(
        find.descendant(of: instruction, matching: find.byType(Card)),
      );
      expect(
        card.shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      );
      for (final width in [900.0, 720.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        expect(find.byType(TransactionReviewSettings), findsOneWidget);
        final logsButton = find.ancestor(
          of: logs,
          matching: find.bySubtype<OutlinedButton>(),
        );
        final buttonBounds = tester.getRect(logsButton);
        expect(find.text('Simulation'), findsNothing);
        final slot = find.widgetWithText(TokenDetailField, 'Simulation slot');
        final value = find.descendant(of: slot, matching: find.text('102'));
        final cluster = find.descendant(
          of: slot,
          matching: find.text('Mainnet'),
        );
        expect(
          tester.getBottomLeft(value).dy,
          lessThanOrEqualTo(tester.getTopLeft(cluster).dy),
        );
        expect(
          tester.getBottomLeft(slot).dy,
          lessThan(tester.getTopLeft(find.text('Estimated network fee')).dy),
        );
        expect(
          find.text('Simulated loaded accounts data size'),
          findsOneWidget,
        );
        final details = tester
            .getRect(value)
            .expandToInclude(tester.getRect(cluster));
        expect(buttonBounds.center.dy, closeTo(details.center.dy, 0.01));
        expect(buttonBounds.left, closeTo(details.right + 16, 0.01));
        expect(
          find.descendant(
            of: logsButton,
            matching: find.byIcon(Icons.terminal),
          ),
          findsOneWidget,
        );
        expect(tester.getTopLeft(slot), tester.getTopLeft(summary));
        if (width < 840) {
          final accounts = find.byType(TransactionReviewAccountTile);
          expect(
            tester.getTopLeft(accounts.first).dy,
            greaterThan(tester.getBottomLeft(instruction).dy),
          );
          expect(
            tester.getTopLeft(summary).dy,
            tester.getBottomLeft(accounts.last).dy + 24,
          );
        } else {
          expect(
            tester.getTopLeft(summary).dx,
            greaterThan(tester.getTopRight(instruction).dx),
          );
        }
        final tile = find.descendant(
          of: instruction,
          matching: find.byType(ListTile),
        );
        expect(tile, findsOneWidget);
        expectInstructionAvatars(tester, tile, [first, second]);
        expect(find.text('0.999995 SOL'), findsOneWidget);
        expect(find.text('Max'), findsNothing);
        expect(find.text('Destination'), findsNothing);
        expect(find.byIcon(Icons.delete_outline), findsNothing);
        final label = find.text('#0 · System Program');
        expect(
          tester.getTopLeft(label).dx,
          tester.getTopRight(find.text('Transfer SOL')).dx + 8,
        );
        await tester.tap(tile);
        await tester.pumpAndSettle();
        final dialog = find.byType(TransactionReviewInstructionDialog);
        expect(
          find.descendant(of: dialog, matching: find.byType(AlertDialog)),
          findsOneWidget,
        );
        final dialogLabel = find.descendant(of: dialog, matching: label);
        final dialogTitle = find.descendant(
          of: dialog,
          matching: find.text('Transfer SOL'),
        );
        final labelContext = tester.element(dialogLabel);
        final style = DefaultTextStyle.of(labelContext).style;
        final theme = Theme.of(labelContext);
        expect(style.fontSize, theme.textTheme.bodyLarge?.fontSize);
        expect(style.color, theme.colorScheme.onSurfaceVariant);
        if (width >= 840) {
          double baseline(Finder text) {
            final box = tester.renderObject<RenderBox>(text);
            return tester.getTopLeft(text).dy +
                box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
          }

          expect(baseline(dialogLabel), closeTo(baseline(dialogTitle), 0.01));
          expect(
            tester.getTopLeft(dialogLabel).dx,
            tester.getTopRight(dialogTitle).dx + 8,
          );
        }
        expect(
          tester.getBottomLeft(dialogLabel).dy,
          lessThan(
            tester
                .getTopLeft(
                  find.descendant(of: dialog, matching: find.text('Source')),
                )
                .dy,
          ),
        );
        final amount = find.descendant(
          of: dialog,
          matching: find.textContaining('0.999995', findRichText: true),
        );
        expect(amount, findsOneWidget);
        final fee = find.descendant(
          of: summary,
          matching: find.byType(TokenAmountLabel),
        );
        expect(
          DefaultTextStyle.of(tester.element(amount)).style,
          DefaultTextStyle.of(tester.element(fee)).style,
        );
        final addresses = find.descendant(
          of: dialog,
          matching: find.byType(TransactionWalletAddress),
        );
        expect(
          tester
              .widgetList<TokenFieldLabel>(
                find.descendant(
                  of: dialog,
                  matching: find.byType(TokenFieldLabel),
                ),
              )
              .map((field) => field.label),
          ['Source', 'Destination', 'Amount'],
        );
        final amountLabel = find.descendant(
          of: dialog,
          matching: find.text('Amount'),
        );
        expect(
          tester.getTopLeft(amount).dy,
          greaterThan(tester.getBottomLeft(amountLabel).dy),
        );
        expect(
          tester.getTopLeft(amountLabel).dy,
          greaterThan(tester.getBottomLeft(addresses.last).dy),
        );
        expect(
          find.descendant(of: dialog, matching: find.text(second.toBase58())),
          findsOneWidget,
        );
        expect(
          tester
              .widgetList<AccountAddressAvatar>(
                find.descendant(
                  of: addresses,
                  matching: find.byType(AccountAddressAvatar),
                ),
              )
              .map((avatar) => avatar.address),
          [first, second],
        );
        expect(
          find.descendant(of: addresses, matching: find.byType(SelectionArea)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: addresses,
            matching: find.bySubtype<IconButton>(),
          ),
          findsNothing,
        );
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(dialog, findsNothing);
        expect(logs, findsOneWidget);
        expect(find.text('Simulation log 2'), findsNothing);
        await tester.tap(logs);
        await tester.pumpAndSettle();
        final logsDialog = find.widgetWithText(AlertDialog, 'Simulation logs');
        final line = find.descendant(
          of: logsDialog,
          matching: find.text('Simulation log 2'),
        );
        final copy = find.ancestor(
          of: find.byTooltip('Copy logs'),
          matching: find.byType(IconButton),
        );
        final logSurface = find
            .ancestor(of: line, matching: find.byType(Material))
            .first;
        final bounds = tester.getRect(logSurface).deflate(12);
        expect(tester.getTopLeft(line), bounds.topLeft);
        expect(tester.getTopRight(copy), bounds.topRight);
        expect(tester.getSize(logSurface).height, 104);
        expect(tester.getRect(logsButton), buttonBounds);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(logsDialog, findsNothing);
        expect(tester.getRect(logsButton), buttonBounds);
        expect(find.text('Simulation log 2'), findsNothing);
        if (width < 840) {
          await tester.ensureVisible(find.text(second.toBase58()));
          await tester.pumpAndSettle();
        }
        expect(find.text('Fee payer'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(TransactionReviewAccountTile).first,
            matching: find.text('#0 · Fee payer · Signer · Writable'),
          ),
          findsOneWidget,
        );
        final computeUnits = find.descendant(
          of: settings,
          matching: find.text('Simulated compute units'),
        );
        expect(
          find.ancestor(
            of: computeUnits,
            matching: find.byType(TokenFieldLabel),
          ),
          findsOneWidget,
        );
        expect(find.text('Max'), findsNothing);
        expect(simulator.calls, 2);
      }
      expect(
        builder.drafts.last.instructions.single,
        (original.instructions.single as TransferSolInstructionDraft).copyWith(
          amount: TransferSolAmount.fixed(Lamports(BigInt.from(999995000))),
        ),
      );
      expect(findDetailText('2,000 CU'), findsOneWidget);
      expect(findDetailText('Limit: 2,200 CU'), findsOneWidget);
      expect(findDetailText('Limit: 3,300 bytes'), findsOneWidget);
      expect(find.text('Last valid block height'), findsNothing);
      expect(find.text('1,200'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        container.read(transactionCreationViewModelProvider).requireValue,
        same(original),
      );
      expect(find.text('Max'), findsOneWidget);
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(blockhashReader.calls, 2);
      expect(simulator.calls, 4);
    },
  );

  testWidgets(
    'shows the simulation context without a logs action for empty logs',
    (tester) async {
      await openMaxReview(tester);
      simulator.logs = [];
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('Simulation slot'), findsOneWidget);
      expect(find.text('Mainnet'), findsOneWidget);
      expect(find.text('102'), findsOneWidget);
      expect(find.text('Logs'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Simulation slot')).dy,
        tester.getTopLeft(find.byType(TransactionReviewSummary)).dy,
      );
      expect(find.text('Simulated compute units'), findsOneWidget);
    },
  );

  testWidgets('copies the full scrollable simulation log in the dialog', (
    tester,
  ) async {
    await openMaxReview(tester);
    final lines = List.generate(80, (i) => 'Simulation line $i');
    simulator.logs = lines;
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();
    final content = find.text(lines.join('\n'));
    final surface = find
        .ancestor(of: content, matching: find.byType(Material))
        .first;
    final copy = find.ancestor(
      of: find.byTooltip('Copy logs'),
      matching: find.byType(IconButton),
    );
    final bounds = tester.getRect(surface);
    final logBounds = tester.getRect(content);
    expect(logBounds.topLeft, bounds.deflate(12).topLeft);
    expect(logBounds.bottom, bounds.bottom - 12);
    expect(tester.getTopRight(copy), bounds.deflate(12).topRight);
    expect(logBounds.right, lessThanOrEqualTo(tester.getTopLeft(copy).dx));
    expect(
      tester.widget<Material>(surface).color,
      Theme.of(tester.element(content)).colorScheme.surfaceContainerLowest,
    );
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
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(copied, lines.join('\n'));
    expect(find.text('Logs copied.'), findsOneWidget);
    final before = tester.getTopLeft(content).dy;
    await tester.drag(
      find.widgetWithText(AlertDialog, 'Simulation logs'),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(content).dy, lessThan(before));
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
    'retries temporary reads but keeps simulation errors and logs visible',
    (tester) async {
      await openMaxReview(tester);
      blockhashReader.transientFailures = 1;
      simulator.error = TransactionExecutionError.instruction(
        instructionIndex: InstructionIndex(0),
        kind: 'Custom',
        customCode: CustomProgramErrorCode(17),
      );
      await tester.tap(find.text('Review'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Review unavailable'), findsNothing);
      expect(find.byType(TransactionCreationView), findsOneWidget);
      expect(
        find.byType(TransactionReviewView, skipOffstage: false),
        findsNothing,
      );
      expect(
        tester.widget<FilledButton>(find.bySubtype<FilledButton>()).onPressed,
        isNull,
      );
      await tester.pumpAndSettle();
      expect(blockhashReader.calls, 2);
      expect(
        find.widgetWithText(AlertDialog, 'Simulation failed'),
        findsOneWidget,
      );
      expect(find.byType(TransactionCreationView), findsOneWidget);
      expect(
        find.byType(TransactionReviewView, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(
        find.text('Instruction #0 · Custom program error 17'),
        findsOneWidget,
      );
      await tester.tap(find.text('Simulation logs'));
      await tester.pumpAndSettle();
      expect(find.text('Simulation log 1'), findsOneWidget);
      expect(simulator.calls, 1);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Create transaction'), findsOneWidget);
      expect(find.text('Max'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      simulator.error = null;
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionReviewView), findsOneWidget);
      expect(simulator.calls, 3);
    },
  );

  testWidgets(
    'reviews Create idempotent alone with explicit message settings',
    (tester) async {
      await openHistory(tester, 900);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      final mint = MintAccountAddress(address(41));
      final ata = TokenAccountAddress(address(55));
      associatedAddressDeriver.addresses[(
            second,
            mint,
            TokenProgram.token2022,
          )] =
          ata;
      final model = container.read(
        transactionCreationViewModelProvider.notifier,
      );
      model.save(
        InstructionDraft.createIdempotent(
          funder: first,
          wallet: second,
          mint: mint,
          tokenProgram: TokenProgram.token2022,
        ),
      );
      model.updateConfig((config) {
        return config.copyWith(
          computeUnitLimit: ComputeUnitLimit.fixed(
            ComputeUnits(BigInt.from(10000)),
          ),
          loadedAccountsDataSizeLimit: LoadedAccountsDataSizeLimit.fixed(
            TransactionByteSize(65536),
          ),
          heapSize: TransactionByteSize(32768),
          priorityFee: Lamports(BigInt.from(500)),
        );
      });
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('Create idempotent'), findsOneWidget);
      final tile = find.byType(TransactionReviewInstructionTile);
      expect(
        find.descendant(of: tile, matching: find.text(ata.value.toBase58())),
        findsOneWidget,
      );
      expect(find.text('Funder'), findsNothing);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      final dialog = find.byType(TransactionReviewInstructionDialog);
      expect(
        tester
            .widgetList<TokenFieldLabel>(
              find.descendant(
                of: dialog,
                matching: find.byType(TokenFieldLabel),
              ),
            )
            .map((field) => field.label),
        ['Funder', 'Associated token account', 'Wallet', 'Mint'],
      );
      expect(find.text('Token program'), findsNothing);
      expect(
        find.descendant(
          of: find.widgetWithText(
            TransactionWalletAddress,
            mint.value.toBase58(),
          ),
          matching: find.text('Token-2022'),
        ),
        findsOneWidget,
      );
      for (final address in [second, mint.value, ata.value]) {
        expect(
          find.descendant(of: dialog, matching: find.text(address.toBase58())),
          findsOneWidget,
        );
      }
      expect(
        tester
            .widget<TransactionWalletAddress>(
              find.widgetWithText(
                TransactionWalletAddress,
                mint.value.toBase58(),
              ),
            )
            .avatar,
        isA<TokenAvatar>(),
      );
      expect(
        tester
            .widget<TokenAccountAvatar>(
              find.descendant(
                of: dialog,
                matching: find.byType(TokenAccountAvatar),
              ),
            )
            .owner,
        second,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(findDetailText('Limit: 10,000 CU'), findsOneWidget);
      expect(findDetailText('Limit: 65,536 bytes'), findsOneWidget);
      expect(findDetailText('32,768 bytes'), findsOneWidget);
      expect(
        findDetailText('Includes a priority fee of 500 lamports'),
        findsOneWidget,
      );
      expect(simulator.calls, 1);
    },
  );

  testWidgets('ignores a late simulation error after cancelling review', (
    tester,
  ) async {
    await openMaxReview(tester);
    final pending = Completer<void>();
    simulator.pending = pending;
    simulator.error = const TransactionExecutionError.transaction(
      'AccountNotFound',
    );
    await tester.tap(find.text('Review'));
    await tester.pump();
    expect(simulator.calls, 1);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(TransactionReviewView), findsNothing);
    expect(find.text('Max'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.bySubtype<FilledButton>()).onPressed,
      isNotNull,
    );
  });

  testWidgets('back cancels simulation retries without leaving the editor', (
    tester,
  ) async {
    await openMaxReview(tester);
    blockhashReader.transientFailures = 5;
    await tester.tap(find.text('Review'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(blockhashReader.calls, 1);
    expect(simulator.calls, 0);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Max'), findsOneWidget);
  });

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

  testWidgets(
    'Close cannot empty frozen or separately owned accounts',
    (tester) async {
      final token = holding(10, TokenProgram.token2022, 2);
      final frozen = token.accounts.first.copyWith(frozen: true);
      final foreign = token.accounts.last.copyWith(
        owner: second,
        closeAuthority: first,
      );
      final holdings = _Holdings([
        token.copyWith(accounts: [frozen]),
      ]);
      addTearDown(holdings.changes.close);
      final chain = _ReviewAccounts(holdings.holdings);
      chain.accounts[foreign.address.value] = Account.data(
        DataAccount.token(foreign),
      );
      await openTokens(
        tester,
        1200,
        holdings: holdings,
        accounts: chain,
        mintReader: chain.mintReader,
      );
      final router = container.read(routerProvider);
      for (final source in [frozen, foreign]) {
        final address = source.address.value.toBase58();
        router.go('/tokens/account/$address');
        await tester.pumpAndSettle();
        final close = find.descendant(
          of: find.byType(TokenAccountDetailView),
          matching: find.widgetWithText(FilledButton, 'Close'),
        );
        expect(tester.widget<FilledButton>(close).enabled, isFalse);
        router.go(TokenAccountCloseRoute(account: address).location);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('remaining tokens cannot be transferred'),
          findsOneWidget,
        );
        expect(find.text('Token destination *'), findsNothing);
        expect(
          tester
              .widget<TextButton>(find.widgetWithText(TextButton, 'Add'))
              .enabled,
          isFalse,
        );
      }
    },
  );

  testWidgets('Close fixes Burn checked for a non-transferable mint', (
    tester,
  ) async {
    final token = holding(20, TokenProgram.token2022, 2).copyWith.mintAccount(
      extensions: [
        const MintExtension.known(MintExtensionType.nonTransferable),
      ],
    );
    final source = token.accounts.first;
    final holdings = _Holdings([token]);
    addTearDown(holdings.changes.close);
    final chain = _ReviewAccounts([token]);
    await openTokens(
      tester,
      1200,
      holdings: holdings,
      accounts: chain,
      mintReader: chain.mintReader,
    );
    container
        .read(routerProvider)
        .go('/tokens/account/${source.address.value.toBase58()}');
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(TokenAccountDetailView),
        matching: find.text('Close'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Token destination *'), findsNothing);
    expect(find.text('Transfer checked'), findsNothing);
    expect(find.text('Burn checked'), findsOneWidget);
    expect(find.textContaining('irreversible'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    final instructions = container
        .read(transactionCreationViewModelProvider)
        .requireValue!
        .instructions;
    expect(instructions, [
      InstructionDraft.burnChecked(
        tokenProgram: source.program,
        account: source.address,
        mint: source.mint,
        authority: first,
        amount: source.amount,
        decimals: token.mintAccount.decimals,
      ),
      InstructionDraft.closeAccount(
        tokenProgram: source.program,
        account: source.address,
        destination: first,
        owner: first,
      ),
    ]);
  });

  testWidgets('one confirmation lists all burns and expires with its review', (
    tester,
  ) async {
    final original = exampleToken();
    final other = holding(20, TokenProgram.token2022, 6);
    final holdings = _Holdings([original, other]);
    addTearDown(holdings.changes.close);
    final chain = _ReviewAccounts(holdings.holdings);
    await openHistory(
      tester,
      390,
      holdings: holdings,
      accounts: chain,
      mintReader: chain.mintReader,
    );
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    final draft = container.read(transactionCreationViewModelProvider.notifier);
    for (final holding in holdings.holdings) {
      final token = holding.accounts.first;
      draft.save(
        InstructionDraft.burnChecked(
          tokenProgram: token.program,
          account: token.address,
          mint: token.mint,
          authority: first,
          amount: token.amount,
          decimals: holding.mintAccount.decimals,
        ),
      );
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign & send'));
    await tester.pumpAndSettle();
    final confirmation = find.widgetWithText(AlertDialog, 'Burn tokens?');
    expect(confirmation, findsOneWidget);
    final amounts = tester.widgetList<TokenAmountLabel>(
      find.descendant(
        of: confirmation,
        matching: find.byType(TokenAmountLabel),
      ),
    );
    expect(amounts.map((item) => item.amount), ['20000', '2']);
    for (final holding in holdings.holdings) {
      expect(
        find.descendant(
          of: confirmation,
          matching: find.text(holding.mintAccount.address.value.toBase58()),
        ),
        findsOneWidget,
      );
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(confirmation, findsNothing);
    expect(signer.requests, isEmpty);
    final model = container.read(transactionReviewViewModelProvider.notifier);
    final decision = Completer<bool>();
    final approval = model.submit(confirmBurn: (_) => decision.future);
    model.review();
    await tester.pumpAndSettle();
    decision.complete(true);
    await approval;
    expect(signer.requests, isEmpty);
    expect(sender.transactions, isEmpty);
  });

  testWidgets('Close uses the effective authority and returns wrapped SOL', (
    tester,
  ) async {
    final token = holding(10, TokenProgram.token2022, 9);
    final native = token.accounts.first.copyWith(
      mint: MintAccountAddress(
        AccountAddress.fromBase58(
          '9pan9bMn5HatX4EJdBwg9VgCa7Uz5HL8N1m5D3NdXejP',
        ),
      ),
      isNative: Lamports(BigInt.from(2039280)),
      lamports: Lamports(BigInt.from(4039280)),
      owner: second,
      closeAuthority: first,
    );
    final denied = token.accounts.last.copyWith(
      closeAuthority: second,
      amount: TokenAmount(BigInt.zero),
    );
    final holdings = _Holdings([
      token.copyWith(accounts: [denied]),
    ]);
    addTearDown(holdings.changes.close);
    final chain = _ReviewAccounts(holdings.holdings);
    chain.accounts[native.address.value] = Account.data(
      DataAccount.token(native),
    );
    await openTokens(
      tester,
      1200,
      holdings: holdings,
      accounts: chain,
      mintReader: chain.mintReader,
    );
    final router = container.read(routerProvider);
    for (final location in [
      '/tokens/close-account',
      '/tokens/close-account?account=invalid',
    ]) {
      router.go(location);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/tokens');
    }
    router.go('/tokens/account/${denied.address.value.toBase58()}');
    await tester.pumpAndSettle();
    final page = find.byType(TokenAccountDetailView);
    expect(
      tester.widget<TokenAccountDetailView>(page).isCloseAuthority,
      isFalse,
    );
    router.go(
      TokenAccountCloseRoute(account: denied.address.value.toBase58()).location,
    );
    await tester.pumpAndSettle();
    expect(find.text('This account is unavailable to close.'), findsOneWidget);
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Add')).enabled,
      isFalse,
    );
    router.go('/tokens/account/${native.address.value.toBase58()}');
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: page, matching: find.text('Send')),
      findsNothing,
    );
    await tester.tap(find.descendant(of: page, matching: find.text('Close')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Current balance: 0.00403928 SOL'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    final avatar = find.descendant(
      of: find.widgetWithText(ListTile, 'Close account'),
      matching: find.byType(TokenAccountAvatar),
    );
    expect(tester.widget<TokenAccountAvatar>(avatar).owner, second);
    expect(
      container
          .read(transactionCreationViewModelProvider)
          .requireValue!
          .instructions,
      [
        InstructionDraft.closeAccount(
          account: native.address,
          tokenProgram: native.program,
          owner: first,
          destination: first,
        ),
      ],
    );
  });

  testWidgets('reviews Close account in Token-2022 account order', (
    tester,
  ) async {
    await openHistory(tester, 390);
    await tester.tap(find.byTooltip('Create transaction'));
    await tester.pumpAndSettle();
    final account = AccountAddress(Uint8List(32)..last = 3);
    container
        .read(transactionCreationViewModelProvider.notifier)
        .save(
          InstructionDraft.closeAccount(
            tokenProgram: TokenProgram.token2022,
            account: TokenAccountAddress(account),
            destination: second,
            owner: first,
          ),
        );
    await tester.pumpAndSettle();
    final tile = find.widgetWithText(ListTile, 'Close account');
    expectInstructionAvatars(tester, tile, [account]);
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    final row = find.byType(TransactionReviewInstructionTile);
    expectInstructionAvatars(tester, row, [account]);
    expect(find.text('#0 · Token-2022'), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    final fields = tester.widgetList<TransactionWalletAddress>(
      find.descendant(
        of: find.byType(TransactionReviewInstructionDialog),
        matching: find.byType(TransactionWalletAddress),
      ),
    );
    expect(fields.map((field) => (field.label, field.address)), [
      ('Account', account),
      ('Destination', second),
      ('Owner', first),
    ]);
  });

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
        expectInstructionAvatars(tester, tile, [source, destination]);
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
      final heading = find.byType(InstructionDialogTitle);
      expect(heading, findsOneWidget);
      expect(
        find.descendant(of: heading, matching: find.textContaining('#')),
        findsNothing,
      );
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
      expectInstructionAvatars(tester, tile, [
        second,
        original.value,
        originalAddress,
      ]);
      expect(
        find.descendant(of: tile, matching: find.byType(TokenAvatar)),
        findsNWidgets(2),
      );
      expect(
        tester
            .widget<TokenAccountAvatar>(
              find.descendant(
                of: tile,
                matching: find.byType(TokenAccountAvatar),
              ),
            )
            .owner,
        second,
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
      expect(
        find.descendant(
          of: heading,
          matching: find.text('#0 · Associated Token Program'),
        ),
        findsOneWidget,
      );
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
      'previews the associated address without a copy button at $width',
      (tester) async {
        final mint = exampleToken().mintAccount.copyWith(
          address: MintAccountAddress(
            AccountAddress.fromBase58(
              'So11111111111111111111111111111111111111112',
            ),
          ),
        );
        final pending = Completer<void>();
        final reads = <MintAccountAddress>[];
        final reader = TestMintAccountReader((addresses) {
          reads.addAll(addresses);
          return pending.future.then((_) => {mint.address: mint}).asStream();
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
        await expectFieldProgress(
          tester,
          fields.last,
          'Checking mint',
          pending.complete,
        );
        expect(label, findsNothing);
        await tester.enterText(fields.first, first.toBase58());
        await tester.pumpAndSettle();
        expect(find.text(initial), findsOneWidget);
        expect(
          tester.getTopLeft(label).dy,
          greaterThan(tester.getBottomLeft(find.text('Funder')).dy),
        );
        expect(
          tester.getBottomLeft(find.text(initial)).dy,
          lessThan(tester.getTopLeft(fields.first).dy),
        );
        expect(
          tester.getBottomLeft(fields.first).dy,
          lessThan(tester.getTopLeft(fields.last).dy),
        );
        await tester.enterText(fields.first, 'invalid');
        await tester.pumpAndSettle();
        expect(label, findsNothing);
        await tester.enterText(
          fields.first,
          wallet.toBase58(),
        );
        await tester.pumpAndSettle();
        expect(find.text(initial), findsNothing);
        expect(find.text(updated), findsOneWidget);
        expect(reads, [mint.address]);
        final associated = find.widgetWithText(
          TransactionWalletAddress,
          'Associated token account',
        );
        expect(
          find.descendant(of: associated, matching: find.byIcon(Icons.copy)),
          findsNothing,
        );
        expect(
          find.descendant(of: associated, matching: find.byType(SelectionArea)),
          findsOneWidget,
        );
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
        expectSuggestionMenuColor(tester, find.text('My accounts'));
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
      expectSuggestionMenuColor(tester, find.text(firstMint));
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
      accounts.accounts[first] = Account.system(
        SystemAccount(
          address: first,
          lamports: Lamports(BigInt.from(1000000000)),
          data: AccountData(Uint8List(0)),
        ),
      );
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
          find.byType(DropdownMenuFormField<MintAccountAddress?>),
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
      final heading = find.byType(InstructionDialogTitle);
      expect(
        find.descendant(of: heading, matching: find.textContaining('#')),
        findsNothing,
      );
      expect(
        find.descendant(of: heading, matching: find.text('Token Program')),
        findsOneWidget,
      );
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('My accounts'), findsOneWidget);
      expectSuggestionMenuColor(tester, find.text('My accounts'));
      expect(find.text('Created in this transaction'), findsNothing);
      expect(
        find.descendant(of: tiles, matching: find.text('Example token')),
        findsNothing,
      );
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
      expect(
        find.descendant(of: heading, matching: find.textContaining('#')),
        findsNothing,
      );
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
      void expectTransferAvatars(Finder tile) {
        expectInstructionAvatars(tester, tile, [
          token.accounts.last.address.value,
          ata.value,
        ]);
        final avatars = find.descendant(
          of: tile,
          matching: find.byType(TokenAccountAvatar),
        );
        expect(
          tester
              .widgetList<TokenAccountAvatar>(avatars)
              .map((avatar) => avatar.owner),
          [first, recent],
        );
      }

      expectTransferAvatars(find.widgetWithText(ListTile, 'Transfer checked'));
      await openTransfer();
      expect(
        find.descendant(of: heading, matching: find.textContaining('#')),
        findsNothing,
      );
      expect(find.text('Created in this transaction'), findsOneWidget);
      expect(
        find.descendant(of: tiles.first, matching: find.text('Example token')),
        findsOneWidget,
      );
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
      builder.additionalAccounts.add(
        TransactionAccount(
          pubkey: ata.value,
          signer: false,
          writable: true,
          source: TransactionAccountSource.transaction,
        ),
      );
      simulator.preBalances = [
        Lamports(BigInt.from(1000000000)),
        Lamports(BigInt.zero),
      ];
      simulator.postBalances = [
        Lamports(BigInt.from(997955720)),
        Lamports(BigInt.from(2039280)),
      ];
      simulator.postTokenBalances = [
        TransactionTokenBalance(
          accountIndex: TransactionAccountIndex(1),
          mint: mint.address,
          owner: recent,
          amount: TokenAmount(BigInt.from(200)),
          decimals: mint.decimals,
        ),
      ];

      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('102'), findsOneWidget);
      final reviewed = find.byType(TransactionReviewInstructionTile);
      expect(reviewed, findsNWidgets(3));
      const corner = Radius.circular(16);
      for (final (index, radius) in const [
        BorderRadius.vertical(top: corner),
        BorderRadius.zero,
        BorderRadius.vertical(bottom: corner),
      ].indexed) {
        final tile = reviewed.at(index);
        final card = tester.widget<Card>(
          find.descendant(of: tile, matching: find.byType(Card)),
        );
        expect(card.shape, RoundedRectangleBorder(borderRadius: radius));
        if (index > 0) {
          expect(
            tester.getTopLeft(tile).dy,
            tester.getBottomLeft(reviewed.at(index - 1)).dy + 2,
          );
        }
      }
      expectInstructionAvatars(tester, reviewed.first, [
        recent,
        mint.address.value,
        ata.value,
      ]);
      expectTransferAvatars(reviewed.at(1));
      expect(find.text('1 EX'), findsNWidgets(2));
      expect(
        find.descendant(
          of: reviewed,
          matching: find.text(ata.value.toBase58()),
        ),
        findsNWidgets(3),
      );
      final rows = find.byType(TransactionReviewAccountTile);
      expect(find.text('Accounts').hitTestable(), findsOneWidget);
      expect(rows, findsNWidgets(2));
      final colors = Theme.of(tester.element(rows.first)).colorScheme;
      for (final row in [rows.first, rows.last]) {
        final surface = tester.widget<Material>(
          find.descendant(of: row, matching: find.byType(Material)).first,
        );
        expect(surface.color, colors.surfaceContainerLowest);
        expect(surface.elevation, 0);
      }
      final instructionSurface = tester.widget<Material>(
        find
            .descendant(of: reviewed.first, matching: find.byType(Material))
            .first,
      );
      expect(instructionSurface.color, isNot(colors.surfaceContainerLowest));
      expect(
        find.descendant(of: rows.first, matching: find.text('System account')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rows.first,
          matching: find.text('#0 · Fee payer · Signer · Writable'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rows.first,
          matching: find.text('-0.00204428 SOL', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: rows.last, matching: find.text('#1 · Writable')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: rows.last, matching: find.text('Token account')),
        findsOneWidget,
      );
      final changes = find.descendant(
        of: rows.last,
        matching: find.byType(TransactionBalanceChanges),
      );
      final avatar = find.descendant(
        of: changes,
        matching: find.byType(TokenAvatar),
      );
      expect(
        tester.widget<TokenAvatar>(avatar).info.symbol,
        const TokenSymbol('EX'),
      );
      expect(
        find.descendant(of: changes, matching: find.byType(SolAvatar)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rows.last,
          matching: find.text('+2 EX', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rows.last,
          matching: find.text('+0.00203928 SOL', findRichText: true),
        ),
        findsOneWidget,
      );
      for (var index = 0; index < 3; index++) {
        expect(
          find.descendant(
            of: reviewed.at(index),
            matching: find.text(
              index == 0
                  ? '#0 · Associated Token Program'
                  : '#$index · Token Program',
            ),
          ),
          findsOneWidget,
        );
      }
      await tester.tap(reviewed.first);
      await tester.pumpAndSettle();
      final dialog = find.byType(TransactionReviewInstructionDialog);
      expect(
        find.descendant(
          of: dialog,
          matching: find.text('#0 · Associated Token Program'),
        ),
        findsOneWidget,
      );
      final mintRows = find.widgetWithText(
        TransactionWalletAddress,
        mint.address.value.toBase58(),
      );
      expect(
        find.descendant(
          of: mintRows,
          matching: find.text('Example token'),
        ),
        findsWidgets,
      );
      final mintRow = find.descendant(of: dialog, matching: mintRows);
      expect(
        find.descendant(of: mintRow, matching: find.byType(ListTile)),
        findsOneWidget,
      );
      final name = find.descendant(
        of: mintRow,
        matching: find.text('Example token'),
      );
      final program = find.descendant(
        of: mintRow,
        matching: find.text('Token Program'),
      );
      expect(
        tester.getTopLeft(program).dx,
        greaterThan(tester.getTopRight(name).dx),
      );
      expect(
        tester.getRect(program).overlaps(tester.getRect(name).inflate(10)),
        isTrue,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      await tester.tap(reviewed.at(1));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: dialog, matching: find.text('#1 · Token Program')),
        findsOneWidget,
      );
      final addresses = find.descendant(
        of: dialog,
        matching: find.byType(TransactionWalletAddress),
      );
      expect(
        tester
            .widgetList<TokenFieldLabel>(
              find.descendant(
                of: dialog,
                matching: find.byType(TokenFieldLabel),
              ),
            )
            .map((field) => field.label),
        ['Source', 'Mint', 'Destination', 'Authority', 'Amount'],
      );
      final amount = find.descendant(
        of: dialog,
        matching: find.byType(TokenAmountLabel),
      );
      final amountContext = tester.element(amount);
      final theme = Theme.of(amountContext);
      final amountStyle = DefaultTextStyle.of(amountContext).style;
      expect(amountStyle.fontSize, theme.textTheme.bodyLarge?.fontSize);
      expect(amountStyle.color, theme.colorScheme.onSurface);
      final amountLabel = find.descendant(
        of: dialog,
        matching: find.text('Amount'),
      );
      expect(
        tester.getTopLeft(amount).dy,
        greaterThan(tester.getBottomLeft(amountLabel).dy),
      );
      expect(
        tester.getTopLeft(amountLabel).dy,
        greaterThan(tester.getBottomLeft(addresses.last).dy),
      );
      expect(
        find.descendant(
          of: dialog,
          matching: find.widgetWithText(
            TransactionWalletAddress,
            'Example token',
          ),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widgetList<TokenAccountAvatar>(
              find.descendant(
                of: dialog,
                matching: find.byType(TokenAccountAvatar),
              ),
            )
            .map((avatar) => avatar.owner),
        [first, recent],
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      await tester.tap(reviewed.at(2));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: dialog, matching: find.text('#2 · Token Program')),
        findsOneWidget,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(simulator.calls, 2);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(accounts.batches, [
        {ata.value},
        {first, ata.value},
      ]);
      container.read(provider.notifier).reorder(0, 1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Check the destination of instruction #0'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(AlertDialog, 'Review unavailable'),
        findsOneWidget,
      );
      expect(
        find.byType(TransactionReviewView, skipOffstage: false),
        findsNothing,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      container.read(provider.notifier).remove(1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Check the destination'), findsOneWidget);
      expect(simulator.calls, 2);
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
        find.byType(DropdownMenuFormField<MintAccountAddress?>),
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
      final accounts = _ReviewAccounts(holdings.holdings);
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
          find.byType(DropdownMenuFormField<MintAccountAddress?>),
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
      final sourceField = find.byType(
        DropdownMenuFormField<TokenAccountAddress>,
      );
      final mintField = find.byType(DropdownMenuFormField<MintAccountAddress?>);
      expect(
        find.descendant(of: sourceField, matching: find.text('Source *')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: mintField, matching: find.text('Mint *')),
        findsOneWidget,
      );
      final requiredHint = find.text('* Required');
      expect(
        find.descendant(of: sourceField, matching: requiredHint),
        findsOneWidget,
      );
      expect(
        find.descendant(of: mintField, matching: requiredHint),
        findsOneWidget,
      );
      expect(
        tester.getBottomLeft(sourceField).dy,
        lessThan(tester.getTopLeft(mintField).dy),
      );
      await tester.tap(sourceField);
      await tester.pumpAndSettle();
      final sourceAddress = newer.accounts.first.address.value.toBase58();
      final namedAddress = find
          .text(original.accounts.first.address.value.toBase58())
          .hitTestable()
          .last;
      final sourceMenuItem = find.ancestor(
        of: namedAddress,
        matching: find.byType(MenuItemButton),
      );
      final tokenName = find.descendant(
        of: sourceMenuItem,
        matching: find.text('Example token'),
      );
      expect(
        tester.getBottomLeft(namedAddress).dy,
        lessThanOrEqualTo(tester.getTopLeft(tokenName).dy),
      );
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text(sourceAddress).hitTestable().last,
            matching: find.byType(MenuItemButton),
          ),
          matching: find.text('Token account'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(sourceAddress).hitTestable().last);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: sourceField, matching: find.text(sourceAddress)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: mintField,
          matching: find.text(newer.mintAccount.address.value.toBase58()),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sourceField, matching: requiredHint),
        findsNothing,
      );
      expect(
        find.descendant(of: sourceField, matching: find.text('Balance: 2')),
        findsOneWidget,
      );
      expect(find.text('Token-2022'), findsOneWidget);
      expect(
        tester.getBottomLeft(mintField).dy,
        lessThan(tester.getTopLeft(fields.first).dy),
      );
      await selectMint(original);
      expect(fieldAvatars, findsNWidgets(2));
      expect(
        tester.widget<TransferFieldAvatar>(fieldAvatars.last).child,
        isA<TokenAvatar>(),
      );
      expect(
        tester
            .widget<TokenAccountAvatar>(
              find.descendant(
                of: fieldAvatars.first,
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

      final pending = Completer<void>();
      accounts.pending = pending;
      await tester.enterText(fields.first, recipient.address.value.toBase58());
      await expectFieldProgress(
        tester,
        fields.first,
        'Checking destination',
        pending.complete,
      );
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
      expect(find.text('#0 · Token-2022'), findsOneWidget);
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
        expect(find.text('#0 · Token-2022'), findsOneWidget);
      }
      holdings.changes.add([original]);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: sourceField,
          matching: find.text(
            'This source is unavailable. Select another token account.',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: mintField, matching: requiredHint),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Save'))
            .onPressed,
        isNull,
      );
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
      expectSuggestionMenuColor(tester, find.text('My accounts'));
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
      expect(find.byType(FloatingActionButton), findsNothing);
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
          ('Token Program / Token-2022', 'Burn checked'),
          ('Token Program / Token-2022', 'Close account'),
          ('Associated Token Program', 'Create idempotent'),
          ('Memo Program', 'Memo'),
          ('Metaplex Core', 'Transfer V1'),
        ]) {
          if (width < 600 && heading == 'Memo Program') {
            await tester.drag(find.byType(BottomSheet), const Offset(0, -300));
            await tester.pumpAndSettle();
          }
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

    testWidgets('adds, edits and reviews a public memo at $width', (
      tester,
    ) async {
      await openHistory(tester, width);
      await tester.tap(find.byTooltip('Create transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add instruction'));
      await tester.pumpAndSettle();
      if (width < 600) {
        await tester.drag(find.byType(BottomSheet), const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Memo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Memo'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Anyone can read'), findsOneWidget);
      expect(
        find.byType(AlertDialog),
        width < 600 ? findsNothing : findsOneWidget,
      );
      final field = find.byType(TextFormField);
      await tester.enterText(field, '   ');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a message.'), findsOneWidget);
      final provider = transactionCreationViewModelProvider;
      expect(container.read(provider).requireValue!.instructions, isEmpty);
      await tester.enterText(field, 'First');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('First'), findsOneWidget);
      await tester.tap(find.text('Memo'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'First',
      );
      const text = '  支払い 🧾\n#123  ';
      await tester.enterText(field, text);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(container.read(provider).requireValue!.instructions, [
        const InstructionDraft.memo(memo: TransactionMemo(text)),
      ]);
      expect(find.text('支払い 🧾 #123'), findsOneWidget);
      await tester.tap(find.text('Memo'));
      await tester.pumpAndSettle();
      await tester.enterText(field, 'Discard me');
      await tester.pumpAndSettle();
      await tester.tap(
        width < 600 ? find.byTooltip('Close') : find.text('Cancel'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      final row = find.byType(TransactionReviewInstructionTile);
      expect(
        find.descendant(of: row, matching: find.text('支払い 🧾 #123')),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(TransactionReviewInstructionDialog),
          matching: find.text(text),
        ),
        findsOneWidget,
      );
    });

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
      final heading = find.byType(InstructionDialogTitle);
      expect(heading, findsOneWidget);
      expect(
        find.descendant(of: heading, matching: find.textContaining('#')),
        findsNothing,
      );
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
      expect(
        tester.getBottomLeft(find.text('Source')).dy,
        lessThan(tester.getTopLeft(find.text('Destination *')).dy),
      );
      expect(
        tester.getBottomLeft(find.text('Destination *')).dy,
        lessThan(tester.getTopLeft(find.text('Amount *')).dy),
      );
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
      expect(
        find.descendant(
          of: heading,
          matching: find.text('#0 · System Program'),
        ),
        findsOneWidget,
      );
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
