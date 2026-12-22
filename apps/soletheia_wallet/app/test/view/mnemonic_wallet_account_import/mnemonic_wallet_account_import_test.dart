import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/mnemonic_wallet_account_import/mnemonic_phrase_field.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _Importer implements MnemonicWalletAccountImporter {
  _Importer(this.repository);

  final TestWalletAccountRepository repository;
  final walletAccount = WalletAccount(
    address: AccountAddress(Uint8List(32)),
    mnemonicDerivation: MnemonicDerivation(
      mnemonicId: MnemonicId(Uint8List(16)),
      derivationPath: DerivationPath.parse("m/44'/501'/0'/0'"),
    ),
  );
  final calls = <(String, String, String)>[];
  final retries = <WalletAccount>[];

  @override
  Future<WalletAccount> import({
    required String phrase,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    calls.add((phrase, passphrase.value, derivationPath.value));
    throw MnemonicWalletAccountImporterException(
      walletAccount,
      Exception('storage unavailable'),
    );
  }

  @override
  Future<void> retrySave(WalletAccount walletAccount) async {
    await repository.save(const TestUnitOfWork(), walletAccount);
    retries.add(walletAccount);
  }
}

void main() {
  testWidgets('wide dialog grows as mnemonic words wrap onto more lines', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1100, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final container = await walletAccountTestContainer();
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.text('Import mnemonic'));
    await tester.pumpAndSettle();

    final surface = find
        .descendant(of: find.byType(Dialog), matching: find.byType(Material))
        .first;
    final initialHeight = tester.getSize(surface).height;
    final editor = find.descendant(
      of: find.byType(MnemonicPhraseField),
      matching: find.byType(TextField),
    );
    await tester.enterText(editor, List.filled(24, 'abandon').join(' '));
    await tester.pumpAndSettle();
    expect(tester.getSize(surface).height, greaterThan(initialHeight));

    tester.view.physicalSize = const Size(1100, 400);
    await tester.pumpAndSettle();
    expect(tester.getSize(surface).height, lessThanOrEqualTo(400));
    expect(
      find.widgetWithText(TextButton, 'Import').hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('commits IME text and edits chips without changing word order', (
    tester,
  ) async {
    final container = await walletAccountTestContainer();
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.text('Import mnemonic'));
    await tester.pumpAndSettle();
    final field = find.byType(MnemonicPhraseField);
    final editor = find.descendant(of: field, matching: find.byType(TextField));
    await tester.showKeyboard(editor);

    const composing = TextEditingValue(
      text: 'あい　',
      selection: TextSelection.collapsed(offset: 3),
      composing: TextRange(start: 0, end: 3),
    );
    tester.testTextInput.updateEditingValue(composing);
    await tester.pump();
    expect(find.byType(InputChip), findsNothing);
    tester.testTextInput.updateEditingValue(
      composing.copyWith(composing: TextRange.empty),
    );
    await tester.pump();
    expect(find.widgetWithText(InputChip, '1. あい'), findsOneWidget);

    await tester.enterText(editor, 'two\nthree four');
    await tester.pump();
    expect(
      tester.widget<MnemonicPhraseField>(field).phrase,
      'あい two three four',
    );
    expect(find.widgetWithText(InputChip, '4. four'), findsOneWidget);
    final second = find.widgetWithText(InputChip, '2. two');
    final surface = find.descendant(
      of: second,
      matching: find.byType(Material),
    );
    expect(tester.getSize(second).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(surface).height, 32);
    expect(
      tester.getRect(second).left -
          tester.getRect(find.widgetWithText(InputChip, '1. あい')).right,
      8,
    );
    await tester.tap(second);
    await tester.pump();
    expect(tester.widget<TextField>(editor).controller!.text, 'two');
    expect(find.widgetWithText(InputChip, '3. three'), findsOneWidget);
    await tester.enterText(editor, 'second ');
    await tester.pump();
    expect(
      tester.widget<MnemonicPhraseField>(field).phrase,
      'あい second three four',
    );
    await tester.enterText(editor, '');
    await tester.pump();
    expect(tester.widget<TextField>(editor).controller!.text, 'second');
    expect(
      tester.widget<MnemonicPhraseField>(field).phrase,
      'あい second three four',
    );

    final lastChip = find.widgetWithText(InputChip, '4. four');
    final decorator = find
        .descendant(of: field, matching: find.byType(InputDecorator))
        .first;
    final end = tester.getRect(decorator).right - 2;
    await tester.tapAt(Offset(end, tester.getCenter(lastChip).dy));
    await tester.pump();
    expect(find.widgetWithText(InputChip, '2. second'), findsOneWidget);
    expect(tester.widget<TextField>(editor).focusNode!.hasFocus, isTrue);
    tester.testTextInput.enterText('five');
    await tester.pump();
    expect(
      tester.widget<MnemonicPhraseField>(field).phrase,
      'あい second three four five',
    );
    expect(find.widgetWithText(InputChip, '5. five'), findsNothing);
    await tester.tap(find.widgetWithText(TextFormField, 'Passphrase'));
    await tester.pump();
    expect(find.widgetWithText(InputChip, '5. five'), findsOneWidget);
    expect(tester.widget<TextField>(editor).focusNode!.hasFocus, isFalse);
  });

  for (final onboarding in [true, false]) {
    testWidgets(
      'validates and retries mnemonic import from ${onboarding ? 'Onboarding' : 'Accounts'}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final repository = TestWalletAccountRepository();
        final original = WalletAccount(
          address: AccountAddress(Uint8List(32)..[0] = 1),
        );
        if (!onboarding) {
          await repository.save(const TestUnitOfWork(), original);
        }
        final importer = _Importer(repository);
        final container = await walletAccountTestContainer(
          repository: repository,
          importer: importer,
        );
        await pumpWalletWidget(
          tester,
          UncontrolledProviderScope(container: container, child: const App()),
        );
        final router = container.read(routerProvider);
        if (!onboarding) {
          router.go('/tokens/accounts');
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Import'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Import mnemonic'));
        await tester.pumpAndSettle();
        final path = find.widgetWithText(TextFormField, 'Derivation path*');
        await tester.ensureVisible(path);
        await tester.tap(path);
        await tester.pumpAndSettle();
        final panel = find
            .ancestor(
              of: find.text("m/44'/501'/1'/0'"),
              matching: find.byType(PhysicalModel),
            )
            .first;
        expect(
          tester.widget<PhysicalModel>(panel).color,
          MenuTheme.of(tester.element(path)).style!.backgroundColor!
              .resolve({}),
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'Import'));
        await tester.pumpAndSettle();
        expect(find.text('Enter a valid BIP-39 mnemonic.'), findsOneWidget);
        expect(importer.calls, isEmpty);
        final phraseField = find.descendant(
          of: find.byType(MnemonicPhraseField),
          matching: find.byType(TextField),
        );
        final passphraseField = find.widgetWithText(
          TextFormField,
          'Passphrase',
        );
        const phrase =
            'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
        await tester.enterText(phraseField, phrase);
        await tester.enterText(passphraseField, 'test');
        await tester.tap(find.widgetWithText(TextButton, 'Import'));
        await tester.pump();
        await tester.pump();
        expect(importer.calls, [(phrase, 'test', "m/44'/501'/0'/0'")]);
        expect(find.text(phrase), findsNothing);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(importer.calls, hasLength(1));
        expect(importer.retries, [importer.walletAccount]);
        expect(
          router.state.uri.path,
          onboarding
              ? '/tokens'
              : '/tokens/accounts/mnemonics/${base58.encode(importer.walletAccount.mnemonicDerivation!.mnemonicId.bytes)}',
        );
        expect(
          await container.read(currentWalletAccountAddressProvider.future),
          importer.walletAccount.address,
        );
      },
    );
  }
}
