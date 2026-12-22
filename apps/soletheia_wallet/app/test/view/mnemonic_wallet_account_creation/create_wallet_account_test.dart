import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/vanity_search.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/test_wallet_account_selection_store.dart';
import '../../support/wallet_account_test_container.dart';

class _FailingSelectionStore extends TestWalletAccountSelectionStore {
  bool fail = true;

  @override
  Future<void> write(AccountAddress? address) async {
    if (fail) throw Exception('preferences unavailable');
    await super.write(address);
  }
}

class _TestKeys implements MnemonicWalletAccountKeyCreator {
  final calls =
      <
        (
          MnemonicWordlist,
          MnemonicWalletAccountCreationMode,
          MnemonicPassphrase,
          DerivationPath,
        )
      >[];
  late Completer<MnemonicWalletAccount> response;
  void Function(VanitySearchProgress?)? reportProgress;

  @override
  Future<MnemonicWalletAccount> create({
    required MnemonicWordlist wordlist,
    required MnemonicWalletAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
    Future<void>? vanitySearchCancellation,
    void Function(VanitySearchProgress?)? onVanitySearchProgress,
  }) {
    reportProgress = onVanitySearchProgress;
    calls.add((wordlist, mode, passphrase, derivationPath));
    response = Completer<MnemonicWalletAccount>();
    if (vanitySearchCancellation != null) {
      final pending = response;
      unawaited(
        vanitySearchCancellation.then((_) {
          if (!pending.isCompleted) {
            pending.completeError(const VanitySearchCancelledException());
          }
        }),
      );
    }
    return response.future;
  }
}

class _FailingRepository extends TestWalletAccountRepository {
  bool fail = true;
  final attempts = <WalletAccount>[];

  @override
  Future<void> save(UnitOfWork uow, WalletAccount walletAccount) async {
    attempts.add(walletAccount);
    if (fail) throw Exception('storage unavailable');
    await super.save(uow, walletAccount);
  }
}

void main() {
  Future<ProviderContainer> startBackgroundSearch(
    WidgetTester tester,
    _TestKeys keys,
    TestWalletAccountRepository repository, {
    double width = 390,
    Future<double?>? vanityRate,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 850);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final existing = WalletAccount(address: AccountAddress(Uint8List(32)));
    await repository.save(const TestUnitOfWork(), existing);
    final container = await walletAccountTestContainer(
      repository: repository,
      keyCreator: keys,
      vanityRate: vanityRate,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/tokens/accounts');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vanity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Prefix'), 'So');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, 'Create'));
    await tester.pump();
    await tester.tap(find.text('Run in background'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(container.read(routerProvider).state.uri.path, '/tokens/accounts');
    expect(find.text('Searching for vanity address'), findsOneWidget);
    expect(keys.calls, hasLength(1));
    return container;
  }

  void checkProgressBar(WidgetTester tester) {
    final surface = find.byType(VanitySearchView);
    expect(find.byType(AlertDialog), findsNothing);
    final bar = find.descendant(
      of: surface,
      matching: find.byType(LinearProgressIndicator),
    );
    final bounds = tester.getRect(bar);
    expect(bounds.left, tester.getRect(surface).left);
    expect(bounds.right, tester.getRect(surface).right);
    expect(
      bounds.top,
      greaterThan(tester.getBottomLeft(find.text('Vanity address search')).dy),
    );
    final cancel = find.widgetWithText(FilledButton, 'Cancel search');
    expect(
      find.descendant(of: cancel, matching: find.byIcon(Icons.close)),
      findsOneWidget,
    );
    final button = tester.getRect(cancel);
    final face = find.descendant(of: cancel, matching: find.byType(Material));
    expect(tester.getSize(face).height, 40);
    expect(button.height, 48);
    final prefix = tester.getTopLeft(find.text('Prefix'));
    expect(button.top, greaterThan(bounds.bottom));
    expect(button.bottom, lessThan(prefix.dy));
    expect(button.left, prefix.dx);
    expect(tester.widget<LinearProgressIndicator>(bar).value, isNull);
  }

  testWidgets('background progress can be reopened and cancelled in Accounts', (
    tester,
  ) async {
    final keys = _TestKeys();
    final repository = TestWalletAccountRepository();
    final measuredRate = Completer<double?>();
    final container = await startBackgroundSearch(
      tester,
      keys,
      repository,
      vanityRate: measuredRate.future,
    );
    final row = find.text('Searching for vanity address');
    keys.reportProgress!(
      const VanitySearchProgress(attempts: 1234, elapsed: Duration(seconds: 9)),
    );
    await tester.pump();
    expect(find.text('1,234 attempts · 9s'), findsOneWidget);
    await tester.tap(row);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(
      container.read(routerProvider).state.uri.path,
      '/tokens/accounts/vanity-search',
    );
    expect(row, findsNothing);
    expect(find.text('Vanity address search'), findsOneWidget);
    expect(find.text('So'), findsOneWidget);
    expect(find.text('Suffix'), findsNothing);
    expect(find.text('1,234'), findsOneWidget);
    checkProgressBar(tester);
    final attempts = find.textContaining('Expected attempts: ≈');
    final estimate = find.textContaining('Estimated time: 50% within');
    expect(attempts, findsOneWidget);
    expect(estimate, findsNothing);
    measuredRate.complete(1000);
    await tester.pump();
    await tester.pump();
    final time = tester.widget<Text>(estimate).data!;
    expect(time, contains('95% within'));
    expect(
      tester.getTopLeft(attempts).dy,
      greaterThan(tester.getBottomLeft(find.text('1,234')).dy),
    );
    expect(
      tester.getTopLeft(estimate).dy,
      greaterThan(tester.getBottomLeft(find.text('9s')).dy),
    );
    keys.reportProgress!(
      const VanitySearchProgress(
        attempts: 2345,
        elapsed: Duration(seconds: 17),
      ),
    );
    await tester.pump();
    expect(find.text('2,345'), findsOneWidget);
    expect(find.text('17s'), findsOneWidget);
    expect(find.text(time), findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(container.read(routerProvider).state.uri.path, '/tokens/accounts');
    expect(keys.response.isCompleted, isFalse);
    await tester.tap(row);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(time), findsOneWidget);
    await tester.tap(find.text('Cancel search'));
    await tester.pumpAndSettle();
    expect(keys.response.isCompleted, isTrue);
    expect(row, findsNothing);
    expect(find.text('Vanity address search'), findsNothing);
    expect(container.read(routerProvider).state.uri.path, '/tokens/accounts');
    expect(await repository.watchAll().first, hasLength(1));
    container.read(routerProvider).go('/tokens/accounts/vanity-search');
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).state.uri.path, '/tokens/accounts');
    expect(find.byType(VanitySearchView), findsNothing);
  });

  testWidgets(
    'saving disables cancellation and completion closes only progress',
    (
      tester,
    ) async {
      final keys = _TestKeys();
      final container = await startBackgroundSearch(
        tester,
        keys,
        TestWalletAccountRepository(),
        width: 1200,
        vanityRate: Future.value(1000),
      );
      final router = container.read(routerProvider);
      router.go('/tokens/accounts/private-keys');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Searching for vanity address'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(router.state.uri.path, '/tokens/accounts/vanity-search');
      final row = find.widgetWithText(ListTile, 'Searching for vanity address');
      expect(tester.widget<ListTile>(row).selected, isTrue);
      expect(
        tester.getTopRight(row).dx,
        lessThan(tester.getTopLeft(find.byType(VanitySearchView)).dx),
      );
      checkProgressBar(tester);
      expect(find.textContaining('95% within'), findsOneWidget);
      keys.reportProgress!(null);
      await tester.pump();
      final cancel = find.widgetWithText(FilledButton, 'Cancel search');
      expect(tester.widget<FilledButton>(cancel).onPressed, isNull);
      final created = MnemonicWalletAccount(
        address: AccountAddress(Uint8List(32)..[0] = 2),
        mnemonicId: MnemonicId(Uint8List(16)),
      );
      keys.response.complete(created);
      await tester.pumpAndSettle();
      expect(find.text('Vanity address search'), findsNothing);
      expect(find.text('Searching for vanity address'), findsNothing);
      expect(find.text(created.address.toBase58()), findsOneWidget);
      expect(router.state.uri.path, '/tokens/accounts');
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'resizing preserves progress and switching groups leaves the search running',
    (tester) async {
      final keys = _TestKeys();
      final container = await startBackgroundSearch(
        tester,
        keys,
        TestWalletAccountRepository(),
      );
      final router = container.read(routerProvider);
      final row = find.widgetWithText(ListTile, 'Searching for vanity address');
      await tester.tap(row);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      for (final width in [840.0, 839.0, 1200.0]) {
        tester.view.physicalSize = Size(width, 850);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(router.state.uri.path, '/tokens/accounts/vanity-search');
        checkProgressBar(tester);
        if (width >= 840) {
          expect(tester.widget<ListTile>(row).selected, isTrue);
        } else {
          expect(row, findsNothing);
        }
      }
      await tester.tap(find.text('Private key imports'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<ListTile>(row).selected, isFalse);
      expect(keys.response.isCompleted, isFalse);
      expect(router.state.uri.path, '/tokens/accounts/private-keys');
      keys.response.complete(
        MnemonicWalletAccount(
          address: AccountAddress(Uint8List(32)..[0] = 2),
          mnemonicId: MnemonicId(Uint8List(16)),
        ),
      );
      await tester.pumpAndSettle();
      expect(row, findsNothing);
      expect(router.state.uri.path, '/tokens/accounts/private-keys');
      expect(find.text('Vanity account created.'), findsOneWidget);
    },
  );

  testWidgets('background completion preserves the current account and route', (
    tester,
  ) async {
    final keys = _TestKeys();
    final repository = _FailingRepository()..fail = false;
    final container = await startBackgroundSearch(
      tester,
      keys,
      repository,
      width: 1200,
    );
    final router = container.read(routerProvider);
    final address = await container.read(
      currentWalletAccountAddressProvider.future,
    );
    router.go('/tokens');
    await tester.pumpAndSettle();
    expect(keys.response.isCompleted, isFalse);
    final created = MnemonicWalletAccount(
      address: AccountAddress(Uint8List(32)..[0] = 2),
      mnemonicId: MnemonicId(Uint8List(16)),
    );
    repository.fail = true;
    keys.reportProgress!(null);
    keys.response.complete(created);
    await tester.pump();
    expect(find.text('Vanity account created.'), findsNothing);
    repository.fail = false;
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Vanity account created.'), findsOneWidget);
    expect(keys.calls, hasLength(1));
    expect(router.state.uri.path, '/tokens');
    expect(
      await container.read(currentWalletAccountAddressProvider.future),
      address,
    );
    router.go('/tokens/accounts');
    await tester.pumpAndSettle();
    expect(find.text('Searching for vanity address'), findsNothing);
    expect(find.text(created.address.toBase58()), findsOneWidget);
  });

  testWidgets('a second form cannot start another concurrent vanity search', (
    tester,
  ) async {
    final keys = _TestKeys();
    final container = await startBackgroundSearch(
      tester,
      keys,
      TestWalletAccountRepository(),
      width: 1200,
    );
    await tester.tap(find.text('Searching for vanity address'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(VanitySearchView), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Vanity'));
    await tester.pump();
    final submit = find.widgetWithText(TextButton, 'Create');
    expect(tester.widget<TextButton>(submit).onPressed, isNull);
    await tester.tap(find.text('Random'));
    await tester.pump();
    expect(tester.widget<TextButton>(submit).onPressed, isNotNull);
    expect(keys.calls, hasLength(1));
    keys.response.completeError(Exception('search failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not create the vanity account.'), findsOneWidget);
    await tester.tap(find.text('Vanity'));
    await tester.pump();
    expect(tester.widget<TextButton>(submit).onPressed, isNotNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).state.uri.path, '/tokens/accounts');
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
  });

  testWidgets('creating another account selects the created address', (
    tester,
  ) async {
    final repository = TestWalletAccountRepository();
    final first = WalletAccount(address: AccountAddress(Uint8List(32)));
    final selected = WalletAccount(
      address: AccountAddress(Uint8List(32)..[0] = 1),
    );
    final created = MnemonicWalletAccount(
      address: AccountAddress(Uint8List(32)..[0] = 2),
      mnemonicId: MnemonicId(Uint8List(16)),
    );
    await repository.save(const TestUnitOfWork(), first);
    await repository.save(const TestUnitOfWork(), selected);
    final selection = TestWalletAccountSelectionStore()
      ..address = selected.address;
    final keys = _TestKeys();
    final container = await walletAccountTestContainer(
      repository: repository,
      walletAccountStore: selection,
      keyCreator: keys,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/tokens/accounts');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Create'));
    await tester.pump();
    keys.response.complete(created);
    await tester.pumpAndSettle();
    expect(
      (await repository.watchAll().first).map((a) => a.address),
      contains(created.address),
    );
    expect(
      await container.read(currentWalletAccountAddressProvider.future),
      created.address,
    );
    expect(await selection.read(), created.address);
    expect(
      container.read(routerProvider).state.uri.path,
      '/tokens/accounts/mnemonics/${base58.encode(created.mnemonicId.bytes)}',
    );
  });

  testWidgets(
    'Vanity validates, estimates, submits the selected pattern and cancels',
    (tester) async {
      final keys = _TestKeys();
      final measuredRate = Completer<double?>();
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(
          container: await walletAccountTestContainer(
            keyCreator: keys,
            vanityRate: measuredRate.future,
          ),
          child: const App(),
        ),
      );
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('18'));
      await tester.tap(find.text('Vanity'));
      await tester.pumpAndSettle();
      final create = find.widgetWithText(TextButton, 'Create');
      await tester.tap(create);
      await tester.pump();
      expect(find.text('Enter a prefix or suffix.'), findsOneWidget);
      final prefix = find.widgetWithText(TextFormField, 'Prefix');
      final suffix = find.widgetWithText(TextFormField, 'Suffix');
      await tester.enterText(prefix, '0');
      await tester.tap(create);
      await tester.pump();
      expect(find.text('Use only Base58 characters.'), findsOneWidget);
      await tester.enterText(prefix, 'z' * 44);
      await tester.tap(create);
      await tester.pump();
      expect(
        find.text('No account address matches this pattern.'),
        findsOneWidget,
      );
      expect(keys.calls, isEmpty);
      await tester.enterText(prefix, 'So');
      await tester.enterText(suffix, '99');
      await tester.pump();
      expect(
        find.textContaining(RegExp(r'Expected attempts: ≈ \d{1,3}(,\d{3})+')),
        findsOneWidget,
      );
      expect(find.textContaining('Estimated time:'), findsNothing);
      measuredRate.complete(1000);
      await tester.pumpAndSettle();
      expect(find.textContaining('50% within'), findsOneWidget);
      expect(find.textContaining('95% within'), findsOneWidget);
      await tester.enterText(prefix, '');
      await tester.enterText(suffix, '9');
      await tester.pump();
      expect(
        find.text('Estimated time: 50% within 0.04s · 95% within 0.17s'),
        findsOneWidget,
      );
      await tester.enterText(prefix, 'So');
      await tester.enterText(suffix, '99');
      await tester.pump();
      await tester.tap(create);
      await tester.pump();
      expect(
        keys.calls.single.$2,
        MnemonicWalletAccountCreationMode.vanity(
          wordCount: MnemonicWordCount.words18,
          pattern: VanityAddressPattern(prefix: 'So', suffix: '99'),
        ),
      );
      final stopButton = find.widgetWithText(TextButton, 'Cancel search');
      expect(find.text('Run in background'), findsNothing);
      final compactPosition = tester.getCenter(stopButton);
      expect(find.text('0 attempts · 0s'), findsOneWidget);
      keys.reportProgress!(
        const VanitySearchProgress(
          attempts: 1248,
          elapsed: Duration(seconds: 12),
        ),
      );
      await tester.pump();
      final progress = find.text('1,248 attempts · 12s');
      expect(progress, findsOneWidget);
      expect(
        tester.getTopLeft(progress).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(AppBar).last).dy),
      );
      expect(tester.getCenter(stopButton), compactPosition);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1200, 850);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pump();
      final widePosition = tester.getCenter(stopButton);
      expect(
        tester.getRect(progress).right,
        lessThan(tester.getRect(stopButton).left),
      );
      keys.reportProgress!(
        const VanitySearchProgress(
          attempts: 12345678,
          elapsed: Duration(seconds: 156),
        ),
      );
      await tester.pump();
      expect(tester.getCenter(stopButton), widePosition);
      await tester.tap(find.text('Cancel search'));
      await tester.pumpAndSettle();
      expect(find.text('Create'), findsOneWidget);
      expect(find.textContaining('attempts ·'), findsNothing);
      await tester.tap(find.text('Random'));
      await tester.pump();
      expect(prefix, findsNothing);
      await tester.tap(create);
      await tester.pump();
      expect(
        keys.calls.last.$2,
        const MnemonicWalletAccountCreationMode.random(
          MnemonicWordCount.words18,
        ),
      );
      keys.response.completeError(Exception('test complete'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('only the selected mode validates its inputs', (tester) async {
    final keys = _TestKeys();
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(
        container: await walletAccountTestContainer(keyCreator: keys),
        child: const App(),
      ),
    );
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final create = find.widgetWithText(TextButton, 'Create');
    await tester.tap(find.text('Custom entropy'));
    await tester.pump();
    await tester.tap(create);
    await tester.pump();
    expect(
      find.text('Enter exactly 32 hexadecimal digits.'),
      findsOneWidget,
    );
    expect(keys.calls, isEmpty);
    final entropy = find.widgetWithText(TextFormField, 'Entropy*');
    await tester.enterText(entropy, 'abcd');
    await tester.tap(find.text('Vanity'));
    await tester.pump();
    expect(entropy, findsNothing);
    await tester.enterText(find.widgetWithText(TextFormField, 'Prefix'), '0');
    await tester.tap(find.text('Custom entropy'));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Entropy*'))
          .controller!
          .text,
      'abcd',
    );
    await tester.tap(find.text('Random'));
    await tester.pump();
    await tester.tap(create);
    await tester.pump();
    expect(
      keys.calls.single.$2,
      const MnemonicWalletAccountCreationMode.random(MnemonicWordCount.words12),
    );
    keys.response.completeError(Exception('test complete'));
    await tester.pumpAndSettle();
  });

  testWidgets('reopening the creation screen resets its form', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(
        container: await walletAccountTestContainer(),
        child: const App(),
      ),
    );
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Custom entropy'));
    await tester.tap(find.text('Custom entropy'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Entropy*'),
      'abcd',
    );

    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Entropy*'), findsNothing);
    await tester.ensureVisible(find.text('Custom entropy'));
    await tester.tap(find.text('Custom entropy'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Entropy*'))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets(
    'Create passes the options to Rust and retries metadata without creating another key',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final keys = _TestKeys();
      final store = _FailingRepository();
      final selection = _FailingSelectionStore();
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(
          container: await walletAccountTestContainer(
            keyCreator: keys,
            walletAccountStore: selection,
            repository: store,
          ),
          child: const App(),
        ),
      );
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(TextButton, 'Create');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(keys.calls.single, (
        MnemonicWordlist.english,
        const MnemonicWalletAccountCreationMode.random(
          MnemonicWordCount.words12,
        ),
        const MnemonicPassphrase.empty(),
        DerivationPath.parse("m/44'/501'/0'/0'"),
      ));
      expect(tester.widget<TextButton>(submit).onPressed, isNull);
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pump();
      await tester.tapAt(const Offset(8, 8));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(submit, findsOneWidget);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      keys.response.completeError(Exception('test failure'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(
          SnackBar,
          'Could not create the account. Try again.',
        ),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final path = find.widgetWithText(TextFormField, 'Derivation path*');
      await tester.ensureVisible(path);
      await tester.tap(path);
      await tester.pumpAndSettle();
      expect(find.text("m/44'/501'/1'/0'"), findsOneWidget);
      expect(find.text("m/44'/501'/2'/0'"), findsOneWidget);
      final panel = find
          .ancestor(
            of: find.text("m/44'/501'/1'/0'"),
            matching: find.byType(PhysicalModel),
          )
          .first;
      expect(
        tester.widget<PhysicalModel>(panel).color,
        MenuTheme.of(tester.element(path)).style!.backgroundColor!.resolve({}),
      );
      await tester.enterText(path, 'm/44/501/2');
      await tester.pumpAndSettle();
      expect(find.text("m/44'/501'/1'/0'"), findsNothing);
      const suggestedPath = "m/44'/501'/2'/0'";
      await tester.tap(find.text(suggestedPath));
      await tester.pumpAndSettle();
      final input = tester.widget<TextField>(
        find.descendant(of: path, matching: find.byType(TextField)),
      );
      expect(input.controller!.text, suggestedPath);
      await tester.enterText(path, 'invalid');
      await tester.pump();
      final invalidPath = find.text('Enter an absolute derivation path.');
      expect(invalidPath, findsNothing);
      expect(tester.widget<TextButton>(submit).onPressed, isNotNull);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(invalidPath, findsOneWidget);
      expect(keys.calls, hasLength(1));
      await tester.enterText(path, "m/44/501/7/0");
      await tester.pump();
      expect(invalidPath, findsNothing);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Passphrase'),
        ' test ',
      );
      await tester.ensureVisible(find.text('Custom entropy'));
      await tester.tap(find.text('Custom entropy'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Entropy*'),
        '0f',
      );
      await tester.pumpAndSettle();
      final invalidEntropy = find.text(
        'Enter exactly 32 hexadecimal digits.',
      );
      expect(invalidEntropy, findsNothing);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(invalidEntropy, findsOneWidget);
      expect(keys.calls, hasLength(1));
      final invalidHex = find.text('Use only hexadecimal digits (0–9, A–F).');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Entropy*'),
        '   ',
      );
      await tester.pumpAndSettle();
      expect(invalidEntropy, findsNothing);
      expect(invalidHex, findsNothing);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(invalidHex, findsOneWidget);
      expect(invalidEntropy, findsNothing);
      expect(keys.calls, hasLength(1));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Entropy*'),
        '0102030405060708090A0b0c0d0e0f10',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      void expectFormEnabled(bool enabled) {
        final menus = tester.widgetList<DropdownMenu<dynamic>>(
          find.byWidgetPredicate((widget) => widget is DropdownMenu<dynamic>),
        );
        expect(menus.map((menu) => menu.enabled), [enabled]);
        final entropy = tester.widget<TextField>(
          find.widgetWithText(TextField, 'Entropy*'),
        );
        expect(entropy.enabled, enabled);
        expect(tester.widget<TextButton>(submit).onPressed != null, enabled);
      }

      expectFormEnabled(false);
      expect(keys.calls.last.$3.value, ' test ');
      expect(keys.calls.last.$4.value, "m/44'/501'/7'/0'");
      final mode =
          keys.calls.last.$2 as EntropyMnemonicWalletAccountCreationMode;
      expect(mode.entropy.bytes, List.generate(16, (i) => i + 1));
      final created = MnemonicWalletAccount(
        address: AccountAddress(Uint8List(32)),
        mnemonicId: MnemonicId(Uint8List(16)),
      );
      keys.response.complete(created);
      await tester.pump();
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(store.attempts, hasLength(1));
      store.fail = false;
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pump();
      await tester.tapAt(const Offset(8, 8));
      await tester.pump();
      tester.view.physicalSize = const Size(390, 844);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(await store.watchAll().first, hasLength(1));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Tokens'), findsNothing);
      selection.fail = false;
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(await selection.read(), created.address);
      expect(keys.calls, hasLength(2));
      expect(store.attempts, hasLength(2));
      expect(store.attempts.last, same(store.attempts.first));
      expect(find.text('Tokens'), findsWidgets);
      expect(find.widgetWithText(SnackBar, 'Account created.'), findsOneWidget);
    },
  );
}
