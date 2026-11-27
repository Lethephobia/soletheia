import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

class _Importer implements PrivateKeyAccountImporter {
  _Importer(this.repository);

  final TestAccountRepository repository;
  final account = Account(address: AccountAddress(Uint8List(32)));
  final calls = <String>[];
  final retries = <Account>[];

  @override
  Future<Account> import({required String privateKey}) async {
    calls.add(privateKey);
    throw PrivateKeyAccountImporterException(
      account,
      Exception('storage unavailable'),
    );
  }

  @override
  Future<void> retrySave(Account account) async {
    await repository.save(const TestUnitOfWork(), account);
    retries.add(account);
  }
}

void main() {
  testWidgets('protects the draft across dismissal and the 600dp breakpoint', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(599, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final container = await accountTestContainer();
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Import private key'));
    await tap(find.byTooltip('Close'));
    expect(find.byType(TextField), findsNothing);
    await tap(find.text('Import private key'));
    await tester.enterText(find.byType(TextField), 'test-draft');
    await tester.pump();
    await tap(find.byTooltip('Close'));
    expect(find.text('Discard changes?'), findsOneWidget);
    await tap(find.text('Keep editing'));
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'test-draft',
    );
    tester.view.physicalSize = const Size(600, 844);
    await tester.pumpAndSettle();
    expect(find.text('Cancel'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'test-draft',
    );
    await tester.tapAt(const Offset(1, 1));
    await tester.pumpAndSettle();
    await tap(find.text('Discard'));
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('validates the form and retries saving without importing twice', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = TestAccountRepository();
    final importer = _Importer(repository);
    final container = await accountTestContainer(
      repository: repository,
      privateKeyImporter: importer,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.text('Import private key'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Import'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid Solana keypair.'), findsOneWidget);
    expect(importer.calls, isEmpty);
    final keyField = find.byType(TextField);
    expect(tester.widget<TextField>(keyField).obscureText, isTrue);
    await tester.enterText(keyField, 'test-keypair');
    await tester.tap(find.widgetWithText(TextButton, 'Import'));
    await tester.pumpAndSettle();
    expect(importer.calls, ['test-keypair']);
    expect(keyField, findsNothing);
    await tester.tap(find.widgetWithText(TextButton, 'Retry saving'));
    await tester.pumpAndSettle();
    expect(importer.calls, hasLength(1));
    expect(importer.retries, [importer.account]);
    expect(container.read(routerProvider).state.uri.path, '/tokens');
  });
  testWidgets(
    'importing from Accounts opens the imported private key account',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1024, 768);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = TestAccountRepository();
      final original = Account(
        address: AccountAddress(Uint8List(32)..[0] = 1),
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: MnemonicId(Uint8List(16)),
          derivationPath: DerivationPath.parse("m/0'"),
        ),
      );
      await repository.save(const TestUnitOfWork(), original);
      final importer = _Importer(repository);
      final container = await accountTestContainer(
        repository: repository,
        privateKeyImporter: importer,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      router.go('/trade/accounts');
      await tester.pumpAndSettle();
      expect(find.text('Private key imports'), findsNothing);
      await tester.tap(find.byTooltip('Add account'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(MenuItemButton, 'Import private key'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'test-keypair');
      await tester.tap(find.widgetWithText(TextButton, 'Import'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Retry saving'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/trade/accounts/private-keys');
      expect(
        await container.read(currentAccountAddressProvider.future),
        importer.account.address,
      );
      expect(find.text('Account imported.'), findsOneWidget);
    },
  );
}
