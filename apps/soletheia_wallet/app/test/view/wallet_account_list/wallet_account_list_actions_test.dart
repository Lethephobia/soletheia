import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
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
  for (final width in [390.0, 599.0, 600.0, 840.0, 1200.0]) {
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
      for (final path in [
        list,
        if (wide) ...[mnemonic, privateKeys],
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(find.byType(FloatingActionButton), findsNothing);
        final create = find.widgetWithText(FilledButton, 'Create');
        final importButton = find.byTooltip('Import');
        expect(find.text('Import'), findsNothing);
        expect(tester.getSize(importButton), const Size.square(48));
        expect(
          tester.getTopLeft(importButton).dx - tester.getTopRight(create).dx,
          2,
        );
        expect(tester.getCenter(create).dy, tester.getCenter(importButton).dy);
        final firstTile = find.byType(ListTile).first;
        expect(tester.getTopLeft(create).dx, tester.getTopLeft(firstTile).dx);
        final appBar = find.widgetWithText(AppBar, 'Accounts');
        expect(
          tester.getTopLeft(create).dy - tester.getBottomLeft(appBar).dy,
          wide ? 12 : 8,
        );
        expect(
          tester.getTopLeft(firstTile).dy - tester.getBottomLeft(create).dy,
          16,
        );
        await tester.tap(create);
        await tester.pumpAndSettle();
        expect(find.byType(MnemonicWalletAccountCreationView), findsOneWidget);
        expect(find.text('Create account'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);

        for (final (label, view) in [
          ('Import mnemonic', MnemonicWalletAccountImportView),
          ('Import private key', PrivateKeyWalletAccountImportView),
        ]) {
          await tester.tap(importButton);
          await tester.pumpAndSettle();
          expect(
            find.byType(BottomSheet),
            width < 600 ? findsOneWidget : findsNothing,
          );
          final action = find.widgetWithText(
            width < 600 ? ListTile : MenuItemButton,
            label,
          );
          if (width >= 600 && path == list) {
            final panel = find
                .ancestor(of: action, matching: find.byType(Material))
                .first;
            final tile = find
                .ancestor(of: firstTile, matching: find.byType(Material))
                .first;
            expect(
              tester.getRect(panel).overlaps(tester.getRect(tile)),
              isTrue,
            );
            final menuSurface = tester.widget<Material>(panel);
            final tileSurface = tester.widget<Material>(tile);
            final colors = Theme.of(tester.element(action)).colorScheme;
            expect(menuSurface.color, colors.surfaceContainerHighest);
            expect(menuSurface.elevation, greaterThan(tileSurface.elevation));
            final contrast =
                (menuSurface.color!.computeLuminance() + 0.05) /
                (tileSurface.color!.computeLuminance() + 0.05);
            expect(contrast, greaterThan(1.3));
          }
          await tester.tap(action);
          await tester.pumpAndSettle();
          expect(find.byType(view), findsOneWidget);
          router.pop();
          await tester.pumpAndSettle();
          expect(router.state.uri.path, path);
        }
      }
      for (final (path, label, view) in [
        (mnemonic, 'Derive account', MnemonicWalletAccountDerivationView),
        (privateKeys, 'Import private key', PrivateKeyWalletAccountImportView),
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(find.byType(FloatingActionButton), findsNothing);
        if (path == mnemonic) {
          expect(
            find.widgetWithText(FilledButton, 'Export mnemonic'),
            findsOneWidget,
          );
        }
        await tester.tap(find.widgetWithText(FilledButton, label));
        await tester.pumpAndSettle();
        expect(find.byType(view), findsOneWidget);
        if (view == MnemonicWalletAccountDerivationView) {
          expect(
            tester
                .widget<MnemonicWalletAccountDerivationView>(find.byType(view))
                .mnemonicId,
            base58.encode(id.bytes),
          );
        }
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);
      }
    });
  }
}
