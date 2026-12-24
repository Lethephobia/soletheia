import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/shell.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/token_list/sol_balance_card.dart';
import 'package:soletheia/wallet_account.dart';

import 'support/pump_wallet_widget.dart';
import 'support/wallet_account_test_container.dart';

class _StartupRepository extends TestWalletAccountRepository {
  int attempts = 0;

  @override
  Stream<List<WalletAccount>> watchAll() {
    if (++attempts == 1) return Stream.error(Exception('database unavailable'));
    return super.watchAll();
  }
}

class _PendingSolReader implements SolBalanceReader {
  @override
  Stream<Lamports> watch(AccountAddress owner) => const Stream.empty();
}

void main() {
  testWidgets('Receive remains available while balances are loading', (
    tester,
  ) async {
    final repository = TestWalletAccountRepository();
    final address = AccountAddress(Uint8List(32)..last = 42);
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: address),
    );
    final container = await walletAccountTestContainer(
      repository: repository,
      solReader: (_) => _PendingSolReader(),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await tester.pump();
    expect(find.text('0 SOL'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Receive'));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiveView), findsOneWidget);
    expect(find.text(address.toBase58()), findsOneWidget);
  });

  testWidgets('retries the initial account load and keeps the active router', (
    tester,
  ) async {
    final repository = _StartupRepository();
    final container = await walletAccountTestContainer(repository: repository);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await tester.pump(const Duration(milliseconds: 999));
    expect(repository.attempts, 1);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(repository.attempts, greaterThanOrEqualTo(2));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingView), findsOneWidget);

    final router = container.read(routerProvider);
    await tester.tap(find.text('Licenses'));
    await tester.pumpAndSettle();
    final location = router.state.uri;
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    await tester.pumpAndSettle();
    expect(container.read(routerProvider), same(router));
    expect(router.state.uri, location);
  });

  testWidgets('guards direct links to either account flow', (tester) async {
    final repository = TestWalletAccountRepository();
    final container = await walletAccountTestContainer(repository: repository);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    router.go('/trade');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/onboarding');

    final address = AccountAddress(Uint8List(32));
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: address),
    );
    await container
        .read(currentWalletAccountAddressProvider.notifier)
        .select(address);
    router.go('/onboarding/licenses');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens');

    router.go('/tokens/scan');
    await tester.pumpAndSettle();
    expect(find.byType(ScanView), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens');

    router.go('/tokens/add-account/create-account');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens/add-account/create-account');
  });

  testWidgets('starts in onboarding without account navigation', (
    tester,
  ) async {
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(
        container: await walletAccountTestContainer(),
        child: const App(),
      ),
    );
    expect(find.byType(OnboardingView), findsOneWidget);
    expect(find.byType(WalletAccountShell), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Import mnemonic'), findsOneWidget);
    expect(find.text('Import private key'), findsOneWidget);
    expect(find.text('BIP-39 mnemonic'), findsNWidgets(2));
    expect(find.text('Ed25519 private key'), findsOneWidget);
    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect(tiles.first.enabled, isTrue);
    expect(tiles[1].enabled, isTrue);
    expect(tiles[2].enabled, isTrue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 240);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Import private key'));
    await tester.ensureVisible(find.text('Licenses'));
    await tester.pumpAndSettle();
    final router = ProviderScope.containerOf(
      tester.element(find.byType(OnboardingView)),
    ).read(routerProvider);
    await tester.tap(find.text('Licenses'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
    expect(router.state.uri.path, '/onboarding/licenses');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingView), findsOneWidget);
    expect(router.state.uri.path, '/onboarding');
    expect(tester.takeException(), isNull);
  });

  testWidgets('seed form adapts, retains inputs and returns to setup', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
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
    expect(find.byType(MnemonicWalletAccountCreationView), findsOneWidget);
    expect(tester.getSize(find.byType(AppBar)).width, 390);
    final wordlist = find.byType(DropdownMenuFormField<MnemonicWordlist>);
    expect(
      tester.getTopLeft(wordlist).dy,
      lessThan(tester.getTopLeft(find.text('Word count')).dy),
    );
    expect(
      tester.getCenter(find.text('12')).dy,
      tester.getCenter(find.text('24')).dy,
    );
    void expectCentered(String label, {required bool selected}) {
      final button = find.widgetWithText(FilledButton, label);
      final check = find.descendant(
        of: button,
        matching: find.byIcon(Icons.check),
      );
      expect(check, selected ? findsOneWidget : findsNothing);
      final text = tester.getRect(find.text(label));
      final content = selected
          ? text.expandToInclude(tester.getRect(check))
          : text;
      expect(content.center.dx, closeTo(tester.getCenter(button).dx, 0.01));
    }

    expectCentered('12', selected: true);
    expectCentered('24', selected: false);
    expectCentered('Random', selected: true);
    expectCentered('Custom entropy', selected: false);
    expect(find.text('Entropy*'), findsNothing);
    await tester.tap(find.text('Custom entropy'));
    await tester.pumpAndSettle();
    expect(find.text('0/32'), findsOneWidget);
    final entropy = 'a' * 33;
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Entropy*'),
      entropy,
    );
    await tester.pumpAndSettle();
    expect(find.text('33/32'), findsOneWidget);
    expect(find.text('Enter exactly 32 hexadecimal digits.'), findsNothing);
    await tester.tap(find.text('24').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Entropy*'))
          .decoration
          ?.helperText,
      '* Required. Enter 64 hexadecimal digits.',
    );
    expect(find.text('Enter exactly 64 hexadecimal digits.'), findsNothing);
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expectCentered('12', selected: false);
    expectCentered('24', selected: true);
    expectCentered('Random', selected: false);
    expectCentered('Custom entropy', selected: true);
    expect(tester.getSize(find.byType(AppBar)).width, 560);
    expect(tester.getTopLeft(wordlist).dx, greaterThan(300));
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Entropy*'))
          .decoration
          ?.helperText,
      '* Required. Enter 64 hexadecimal digits.',
    );
    expect(find.text(entropy), findsOneWidget);
    expect(find.text('33/64'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Create'))
          .onPressed,
      isNotNull,
    );
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('12')).dy,
      tester.getCenter(find.text('24')).dy,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingView), findsOneWidget);
  });

  testWidgets(
    'avatar menu opens settings and account switch above the token screen',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: AccountAddress(Uint8List(32))),
      );
      final second = WalletAccount(
        address: AccountAddress(Uint8List(32)..[31] = 1),
      );
      await repository.save(const TestUnitOfWork(), second);
      final container = await walletAccountTestContainer(
        repository: repository,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      expect(find.byType(WalletAccountShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        find.widgetWithIcon(FloatingActionButton, Icons.qr_code_scanner),
        findsOneWidget,
      );
      expect(find.text('Scan'), findsNothing);
      await tester.tap(find.byTooltip('Scan QR code'));
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/tokens/scan');
      final scanner = find.byType(MobileScanner);
      final appBar = find.widgetWithText(AppBar, 'Scan');
      expect(tester.getTopLeft(scanner), tester.getBottomLeft(appBar));
      expect(tester.getBottomRight(scanner), const Offset(390, 844));
      expect(find.byTooltip('Copy account address'), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      tester.view.physicalSize = const Size(600, 844);
      await tester.pump();
      expect(tester.getTopLeft(scanner), tester.getBottomLeft(appBar));
      expect(tester.getBottomRight(scanner), const Offset(600, 844));
      expect(find.byType(FloatingActionButton), findsNothing);
      tester.widget<MobileScanner>(scanner).onDetect!(
        BarcodeCapture(
          barcodes: [
            Barcode(format: BarcodeFormat.qrCode, rawValue: 'Example'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Example'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.text('Scan again'));
      await tester.pumpAndSettle();
      expect(scanner, findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/tokens');
      final receive = find.descendant(
        of: find.byType(SolBalanceCard),
        matching: find.widgetWithText(FilledButton, 'Receive'),
      );
      await tester.tap(receive);
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/tokens/receive');
      expect(find.byType(FloatingActionButton), findsNothing);
      final address = '1' * 32;
      final wideAddressHeight = tester.getSize(find.text(address)).height;
      tester.view.physicalSize = const Size(280, 844);
      await tester.pumpAndSettle();
      final copyAddress = find.byTooltip('Copy account address');
      expect(copyAddress, findsOneWidget);
      expect(find.text(address), findsOneWidget);
      final addressRect = tester.getRect(find.text(address));
      expect(addressRect.height, greaterThan(wideAddressHeight));
      final copyRect = tester.getRect(copyAddress);
      expect(copyRect.center.dy, addressRect.center.dy);
      expect(copyRect.left - addressRect.right, inInclusiveRange(0, 8));
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await tester.tap(copyAddress);
      await tester.pumpAndSettle();
      expect(copied, address);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/transactions');
      expect(find.text('Transaction history'), findsOneWidget);
      await tester.tap(find.text('Trade'));
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/trade');
      expect(find.widgetWithText(AppBar, 'Trade'), findsOneWidget);
      await tester.tap(find.text('Tokens'));
      await tester.pumpAndSettle();
      expect(find.text('Accounts'), findsNothing);
      final token = tester.element(find.byType(TokenListLayout));
      expect(find.text('Settings'), findsNothing);
      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      final settings = tester.element(find.byType(SettingsView));
      expect(find.text('Accounts'), findsNothing);
      final router = container.read(routerProvider);
      await tester.tap(find.text('Licenses'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.uri.path, '/tokens/settings/licenses');
      expect(find.byType(LicensePage), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/tokens/settings');
      expect(tester.element(find.byType(SettingsView)), same(settings));
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsView), findsOneWidget);
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(TokenListLayout)), same(token));
      expect(find.byType(NavigationRail), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byTooltip('Scan QR code'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MobileScanner), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(router.state.uri.path, '/tokens/scan');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/tokens');
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, '/transactions');
      expect(find.text('Transaction history'), findsOneWidget);
      await tester.tap(find.text('Trade'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/trade');
      expect(find.widgetWithText(AppBar, 'Trade'), findsOneWidget);
      await tester.tap(find.text('Tokens'));
      await tester.pumpAndSettle();
      final menuCenter = tester.getCenter(find.byTooltip('Expand navigation'));
      final scanIcon = find.descendant(
        of: find.byType(NavigationRail),
        matching: find.byIcon(Icons.qr_code_scanner),
      );
      final scanCenter = tester.getCenter(scanIcon);
      final rail = find.byType(NavigationRail);
      expect(menuCenter.dx, tester.getCenter(rail).dx);
      expect(scanCenter.dx, menuCenter.dx);
      expect(
        tester.getTopLeft(find.byType(FloatingActionButton)).dy,
        greaterThan(
          tester.getBottomLeft(find.byTooltip('Expand navigation')).dy,
        ),
      );
      await tester.tap(find.byTooltip('Expand navigation'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(
        tester.getCenter(find.byTooltip('Collapse navigation')),
        menuCenter,
      );
      expect(tester.getCenter(scanIcon), scanCenter);
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
        isTrue,
      );
      expect(
        tester.getCenter(find.byTooltip('Collapse navigation')),
        menuCenter,
      );
      expect(tester.getCenter(scanIcon), scanCenter);
      expect(find.widgetWithText(FloatingActionButton, 'Scan'), findsOneWidget);
      await tester.tap(find.byTooltip('Collapse navigation'));
      await tester.pumpAndSettle();
      final defaultRailWidth = tester.getSize(rail).width;
      final display = tester.platformDispatcher;
      addTearDown(display.clearTextScaleFactorTestValue);
      display.textScaleFactorTestValue = 2.0;
      await tester.pumpAndSettle();
      expect(tester.getSize(rail).width, greaterThan(defaultRailWidth));
      final railCenter = tester.getCenter(rail).dx;
      expect(
        tester.getCenter(find.byTooltip('Expand navigation')).dx,
        railCenter,
      );
      expect(tester.getCenter(scanIcon).dx, railCenter);
      display.clearTextScaleFactorTestValue();
      await tester.pumpAndSettle();
      expect(
        find
            .descendant(
              of: find.byType(NavigationRail),
              matching: find.text('Tokens'),
            )
            .hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Switch account'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byIcon(Icons.check), findsNothing);
      await tester.tap(find.byType(ListTile).last);
      await tester.pumpAndSettle();
      final switched = tester.element(find.byType(TokenListLayout));
      expect(token.mounted, isFalse);
      expect(
        await container.read(currentWalletAccountAddressProvider.future),
        second.address,
      );
      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();
      expect(find.text('Add account'), findsNothing);
      await tester.tap(find.text('Switch account'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check), findsNothing);
      expect(
        tester.widget<ListTile>(find.byType(ListTile).last).selected,
        isTrue,
      );
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(AppBar, 'Accounts'),
          matching: find.byType(BackButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(TokenListLayout)), same(switched));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'account deletion confirms the target and returns to onboarding after the last account',
    (tester) async {
      final repository = TestWalletAccountRepository();
      final first = WalletAccount(
        address: AccountAddress(Uint8List(32)),
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: MnemonicId(Uint8List(16)),
          derivationPath: DerivationPath.parse("m/0'"),
        ),
      );
      final second = WalletAccount(
        address: AccountAddress(Uint8List(32)..[31] = 1),
      );
      await repository.save(const TestUnitOfWork(), first);
      await repository.save(const TestUnitOfWork(), second);
      final container = await walletAccountTestContainer(
        repository: repository,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      const listPath = '/tokens/accounts';
      router.go(listPath);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Private key imports'));
      await tester.pumpAndSettle();
      Future<void> openDeletion(String address) async {
        await tester.tap(
          find.descendant(
            of: find.widgetWithText(ListTile, address),
            matching: find.byIcon(Icons.more_vert),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
      }

      for (final address in ['${'1' * 31}2', '1' * 32]) {
        final beforeDeletion = router.state.uri.path;
        await openDeletion(address);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.textContaining(address),
          ),
          findsOneWidget,
        );
        final cancel = MaterialLocalizations.of(
          tester.element(find.byType(AlertDialog)),
        ).cancelButtonLabel;
        expect(
          DefaultTextStyle.of(tester.element(find.text('Delete'))).style.color,
          DefaultTextStyle.of(tester.element(find.text(cancel))).style.color,
        );
        await tester.tap(find.widgetWithText(TextButton, cancel));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, beforeDeletion);
        await openDeletion(address);
        await tester.tap(find.widgetWithText(TextButton, 'Delete'));
        await tester.pumpAndSettle();
        if (address == '${'1' * 31}2') {
          expect(router.state.uri.path, listPath);
          expect(
            await container.read(currentWalletAccountAddressProvider.future),
            first.address,
          );
          expect(find.text('Private key imports'), findsNothing);
          await tester.tap(find.text('Mnemonic · 1 account'));
          await tester.pumpAndSettle();
        }
      }
      expect(find.byType(OnboardingView), findsOneWidget);
      expect(await repository.watchAll().first, isEmpty);
    },
  );

  testWidgets('uses English for all system languages', (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    addTearDown(dispatcher.clearLocalesTestValue);
    dispatcher.localesTestValue = [const Locale('ja', 'JP')];
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(
        container: await walletAccountTestContainer(),
        child: const App(),
      ),
    );
    expect(find.text('Create account'), findsOneWidget);
    expect(
      Localizations.localeOf(tester.element(find.byType(OnboardingView))),
      const Locale('en'),
    );
    expect(
      MaterialLocalizations.of(tester.element(find.byType(OnboardingView)))
          .backButtonTooltip,
      'Back',
    );
    for (final locale in [const Locale('en', 'US'), const Locale('fr', 'FR')]) {
      dispatcher.localesTestValue = [locale];
      await tester.pumpAndSettle();
      expect(find.text('Create account'), findsOneWidget);
    }
  });
}
