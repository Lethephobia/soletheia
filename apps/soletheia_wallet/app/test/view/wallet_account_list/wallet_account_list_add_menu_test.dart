import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/mnemonic_wallet_account_creation.dart';
import 'package:soletheia/view/mnemonic_wallet_account_derivation.dart';
import 'package:soletheia/view/mnemonic_wallet_account_import.dart';
import 'package:soletheia/view/private_key_wallet_account_import.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

void main() {
  for (final (width, closedSize, margin) in [
    (390.0, 56.0, 16.0),
    (599.0, 56.0, 16.0),
    (600.0, 80.0, 16.0),
    (1199.0, 80.0, 16.0),
    (1200.0, 96.0, 24.0),
    (1600.0, 96.0, 24.0),
  ]) {
    testWidgets('opens account dialogs from Accounts at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = TestWalletAccountRepository();
      final id = MnemonicId(Uint8List(16));
      final address = AccountAddress(Uint8List(32));
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(
          address: address,
          mnemonicDerivation: MnemonicDerivation(
            mnemonicId: id,
            derivationPath: DerivationPath.parse('m/44/501/0/0'),
          ),
        ),
      );
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: AccountAddress(Uint8List(32)..[0] = 2)),
      );
      final container = await walletAccountTestContainer(
        repository: repository,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      const list = '/tokens/accounts';
      final mnemonic = '$list/mnemonics/${base58.encode(id.bytes)}';
      final privateKeys = '$list/private-keys';
      final wide = width >= 840;
      final fab = find.byType(FloatingActionButton);
      for (final path in [
        list,
        if (wide) ...[mnemonic, privateKeys],
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(fab, findsOneWidget);
        expect(tester.widget<FloatingActionButton>(fab).isExtended, isFalse);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byIcon(Icons.add),
          ),
          findsNothing,
        );
        final colors = Theme.of(tester.element(fab)).colorScheme;
        final closed = tester.widget<FloatingActionButton>(fab);
        expect(closed.shape, isA<RoundedRectangleBorder>());
        expect(closed.backgroundColor, colors.primaryContainer);
        final bounds = tester.getRect(fab);
        expect(bounds.size, Size.square(closedSize));
        expect(bounds.bottomRight, Offset(width - margin, 844 - margin));
        await tester.tap(fab);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        final shrinking = tester.getRect(fab);
        if (closedSize == 56) {
          expect(shrinking.size, bounds.size);
        } else {
          expect(shrinking.width, allOf(greaterThan(56), lessThan(closedSize)));
        }
        expect(shrinking.topRight, bounds.topRight);
        await tester.pumpAndSettle();
        final opened = tester.widget<FloatingActionButton>(fab);
        expect(opened.shape, isA<CircleBorder>());
        expect(opened.backgroundColor, colors.primary);
        expect(opened.foregroundColor, colors.onPrimary);
        expect(tester.getSize(fab), const Size.square(56));
        expect(tester.getTopRight(fab), bounds.topRight);
        expect(tester.widget<Icon>(find.byIcon(Icons.close)).size, 20);
        for (final item in find.byType(MenuItemButton).evaluate()) {
          final button = find.byWidget(item.widget);
          final rect = tester.getRect(button);
          final label = find.descendant(
            of: button,
            matching: find.byType(Text),
          );
          final icon = find.descendant(of: button, matching: find.byType(Icon));
          expect(rect.right, closeTo(bounds.right, 0.01));
          expect(tester.getTopLeft(icon).dx - rect.left, closeTo(24, 0.01));
          expect(
            tester.getTopLeft(label).dx - tester.getTopRight(icon).dx,
            closeTo(8, 0.01),
          );
          expect(rect.right - tester.getTopRight(label).dx, closeTo(24, 0.01));
        }
        final first = find.widgetWithText(MenuItemButton, 'Create account');
        expect(
          tester.getSize(first).width,
          lessThan(
            tester
                .getSize(
                  find.widgetWithText(MenuItemButton, 'Import private key'),
                )
                .width,
          ),
        );
        expect(
          tester.getBottomRight(first).dy,
          lessThan(tester.getTopLeft(fab).dy),
        );
        expect(
          find.text('Derive account'),
          path == mnemonic ? findsOneWidget : findsNothing,
        );
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
        expect(first, findsNothing);
        expect(router.state.uri.path, path);
        await tester.tap(fab);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        final restored = tester.widget<FloatingActionButton>(fab);
        expect(tester.getRect(fab), bounds);
        expect(restored.shape, closed.shape);
        expect(restored.backgroundColor, closed.backgroundColor);
        expect(first, findsNothing);

        await tester.tap(fab);
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(first, findsNothing);
        expect(router.state.uri.path, path);

        for (final (label, view) in [
          ('Create account', MnemonicWalletAccountCreationView),
          ('Import mnemonic', MnemonicWalletAccountImportView),
          ('Import private key', PrivateKeyWalletAccountImportView),
          if (path == mnemonic)
            ('Derive account', MnemonicWalletAccountDerivationView),
        ]) {
          await tester.tap(find.byTooltip('Add account'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(MenuItemButton, label));
          await tester.pumpAndSettle();
          expect(find.byType(view), findsOneWidget);
          if (view == MnemonicWalletAccountDerivationView) {
            expect(
              tester
                  .widget<MnemonicWalletAccountDerivationView>(
                    find.byType(view),
                  )
                  .mnemonicId,
              base58.encode(id.bytes),
            );
          }
          router.pop();
          await tester.pumpAndSettle();
          expect(router.state.uri.path, path);
        }
      }
      if (!wide) {
        for (final (path, label, view) in [
          (mnemonic, 'Derive account', MnemonicWalletAccountDerivationView),
          (
            privateKeys,
            'Import private key',
            PrivateKeyWalletAccountImportView,
          ),
        ]) {
          router.go(path);
          await tester.pumpAndSettle();
          expect(fab, findsOneWidget);
          expect(tester.widget<FloatingActionButton>(fab).isExtended, isFalse);
          await tester.tap(find.byTooltip(label));
          await tester.pumpAndSettle();
          expect(find.byType(view), findsOneWidget);
          router.pop();
          await tester.pumpAndSettle();
          expect(router.state.uri.path, path);
        }
      }
    });
  }
}
