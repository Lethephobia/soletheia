import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/mnemonic_account_creation.dart';
import 'package:soletheia/view/mnemonic_account_derivation.dart';
import 'package:soletheia/view/mnemonic_account_import.dart';
import 'package:soletheia/view/private_key_account_import.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

void main() {
  for (final width in [390.0, 720.0, 1024.0]) {
    testWidgets('opens account dialogs from Accounts at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = TestAccountRepository();
      final id = MnemonicId(Uint8List(16));
      final address = AccountAddress(Uint8List(32));
      await repository.save(
        const TestUnitOfWork(),
        Account(
          address: address,
          mnemonicDerivation: MnemonicDerivation(
            mnemonicId: id,
            derivationPath: DerivationPath.parse('m/44/501/0/0'),
          ),
        ),
      );
      final container = await accountTestContainer(repository: repository);
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      const list = '/tokens/accounts';
      final mnemonic = '$list/mnemonics/${base58.encode(id.bytes)}';
      final paths = [
        list,
        if (width == 1024) ...[mnemonic, '$list/private-keys'],
      ];
      for (final path in paths) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(find.text('0 accounts'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
        final compact = width < 600;
        if (compact) {
          await tester.tap(find.byTooltip('Add mnemonic'));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          await tester.tapAt(const Offset(8, 8));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsNothing);
          expect(router.state.uri.path, path);
        }
        for (final (label, view) in [
          ('Create account', MnemonicAccountCreationView),
          ('Import mnemonic', MnemonicAccountImportView),
        ]) {
          await tester.tap(find.byTooltip('Add mnemonic'));
          await tester.pumpAndSettle();
          final sheet = find.byType(BottomSheet);
          expect(sheet, compact ? findsOneWidget : findsNothing);
          final option = compact
              ? find.descendant(
                  of: sheet,
                  matching: find.widgetWithText(ListTile, label),
                )
              : find.widgetWithText(MenuItemButton, label);
          await tester.tap(option);
          await tester.pumpAndSettle();
          expect(sheet, findsNothing);
          expect(find.byType(view), findsOneWidget);
          router.pop();
          await tester.pumpAndSettle();
          expect(router.state.uri.path, path);
        }
      }
      router.go(list);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accounts imported from private keys'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '$list/private-keys');
      expect(find.text('No accounts.'), findsOneWidget);
      await tester.tap(find.byTooltip('Import private key'));
      await tester.pumpAndSettle();
      expect(find.byType(PrivateKeyAccountImportView), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '$list/private-keys');
      router.go(mnemonic);
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.byTooltip('Derive account'));
      await tester.pumpAndSettle();
      expect(find.byType(MnemonicAccountDerivationView), findsOneWidget);
    });
  }
}
