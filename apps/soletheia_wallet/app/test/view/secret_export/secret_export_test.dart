import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

class _MnemonicExporter implements MnemonicExporter {
  var result = Completer<Mnemonic>();
  MnemonicId? requested;

  @override
  Future<Mnemonic> export(MnemonicId id) {
    requested = id;
    return result.future;
  }
}

class _PrivateKeyExporter implements PrivateKeyExporter {
  final result = Completer<PrivateKey>();
  AccountAddress? requested;

  @override
  Future<PrivateKey> export(AccountAddress address) {
    requested = address;
    return result.future;
  }
}

class _Clipboard implements SecureClipboard {
  final copies = <(String, Duration)>[];

  @override
  Future<void> copy(String text, {required Duration expiresIn}) async {
    copies.add((text, expiresIn));
  }
}

void main() {
  for (final width in [390.0, 800.0]) {
    testWidgets(
      'reveals each secret only after its export succeeds on the active detail at width $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final repository = TestAccountRepository();
        final id = MnemonicId(Uint8List(16));
        final address = AccountAddress(Uint8List(32));
        await repository.save(
          const TestUnitOfWork(),
          Account(
            address: address,
            mnemonicDerivation: MnemonicDerivation(
              mnemonicId: id,
              derivationPath: DerivationPath.parse('m/0'),
            ),
          ),
        );
        final mnemonics = _MnemonicExporter();
        final clipboard = _Clipboard();
        final keys = _PrivateKeyExporter();
        final container = await accountTestContainer(
          repository: repository,
          clipboard: clipboard,
          mnemonicExporter: mnemonics,
          privateKeyExporter: keys,
        );
        await pumpWalletWidget(
          tester,
          UncontrolledProviderScope(container: container, child: const App()),
        );
        final router = container.read(routerProvider);
        final group = '/tokens/accounts/mnemonics/${base58.encode(id.bytes)}';
        router.go(group);
        await tester.pumpAndSettle();

        Future<void> choose(String label) async {
          final parent = label == 'Export mnemonic'
              ? find.widgetWithText(AppBar, 'Mnemonic accounts')
              : find.widgetWithText(ListTile, base58.encode(address.bytes));
          await tester.tap(
            find.descendant(of: parent, matching: find.byIcon(Icons.more_vert)),
          );
          await tester.pumpAndSettle();
          if (width == 390) {
            expect(find.widgetWithText(BottomSheet, label), findsOneWidget);
          } else {
            expect(find.widgetWithText(MenuItemButton, label), findsOneWidget);
          }
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsNothing);
        }

        await choose('Export mnemonic');
        expect(mnemonics.requested, id);
        mnemonics.result.completeError(
          const MnemonicExporterCanceledException(),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(SnackBar), findsNothing);

        mnemonics.result = Completer<Mnemonic>();
        await choose('Export mnemonic');
        mnemonics.result.completeError(
          const MnemonicExporterStorageException(-25308),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Keychain could not read the secret (OSStatus -25308).'),
          findsOneWidget,
        );
        expect(find.byType(AlertDialog), findsNothing);

        mnemonics.result = Completer<Mnemonic>();
        await choose('Export mnemonic');
        final words = List.generate(24, (i) => 'word${i + 1}');
        mnemonics.result.complete(Mnemonic(words));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(Chip, '1. word1'), findsOneWidget);
        expect(find.widgetWithText(Chip, '24. word24'), findsOneWidget);
        expect(clipboard.copies, isEmpty);
        await tester.tap(find.widgetWithText(TextButton, 'Copy'));
        await tester.pumpAndSettle();
        expect(clipboard.copies, [
          (words.join(' '), const Duration(seconds: 60)),
        ]);
        final notification = find.widgetWithText(SnackBar, 'Mnemonic copied.');
        expect(notification, findsOneWidget);
        expect(
          ModalRoute.of(tester.element(notification)),
          same(ModalRoute.of(tester.element(find.byType(AlertDialog)))),
        );
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(notification, findsNothing);

        mnemonics.result = Completer<Mnemonic>();
        await choose('Export mnemonic');
        router.go('/tokens/accounts');
        await tester.pumpAndSettle();
        mnemonics.result.complete(Mnemonic(['stale']));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        router.go(group);
        await tester.pumpAndSettle();
        await choose('Export private key');
        expect(keys.requested, address);
        keys.result.complete(const PrivateKey('testBase58Key'));
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(AlertDialog, 'testBase58Key'),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(TextButton, 'Copy'));
        await tester.pumpAndSettle();
        expect(clipboard.copies.last, (
          'testBase58Key',
          const Duration(seconds: 60),
        ));
        expect(
          find.widgetWithText(SnackBar, 'Private key copied.'),
          findsOneWidget,
        );
      },
    );
  }
}
