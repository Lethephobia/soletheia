import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

void main() {
  for (final width in [390.0, 1024.0]) {
    testWidgets('adds an account to the displayed mnemonic at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = TestWalletAccountRepository();
      final id = MnemonicId(Uint8List(16));
      final original = WalletAccount(
        address: AccountAddress(Uint8List(32)),
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: id,
          derivationPath: DerivationPath.parse('m/44/501/0/0'),
        ),
      );
      await repository.save(const TestUnitOfWork(), original);
      final keys = _TestKeyDeriver();
      final container = await walletAccountTestContainer(
        repository: repository,
        deriver: DefaultMnemonicWalletAccountDeriver(
          keys,
          repository,
          const TestUnitOfWorkFactory(),
        ),
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final path = '/tokens/accounts/mnemonics/${base58.encode(id.bytes)}';
      router.go(path);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Derive account'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '$path/add');
      final fields = find.byType(TextFormField);
      expect(
        tester.widget<TextFormField>(fields.last).controller!.text,
        "m/44'/501'/1'/0'",
      );
      await tester.tap(fields.last);
      await tester.pumpAndSettle();
      const suggestion = "m/44'/501'/2'/0'";
      final panel = find
          .ancestor(
            of: find.text(suggestion),
            matching: find.byType(PhysicalModel),
          )
          .first;
      expect(
        tester.widget<PhysicalModel>(panel).color,
        MenuTheme.of(tester.element(fields.last)).style!.backgroundColor!
            .resolve({}),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.last).controller!.text,
        suggestion,
      );
      await tester.enterText(fields.first, 'passphrase');
      await tester.enterText(fields.last, 'bad');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Derive'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an absolute derivation path.'), findsOneWidget);
      await tester.enterText(fields.last, 'm/44/501/9/0');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Derive'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, path);
      expect(
        await container.read(currentWalletAccountAddressProvider.future),
        AccountAddress(Uint8List(32)..[31] = 1),
      );
      expect(keys.passphrase, const MnemonicPassphrase('passphrase'));
    });
  }
}

final class _TestKeyDeriver implements MnemonicWalletAccountKeyDeriver {
  MnemonicPassphrase? passphrase;
  @override
  Future<AccountAddress> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required AccountAddress existingAddress,
    required DerivationPath existingPath,
    required DerivationPath newPath,
  }) async {
    this.passphrase = passphrase;
    return AccountAddress(Uint8List(32)..[31] = 1);
  }
}
