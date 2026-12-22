import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';

import '../support/pump_wallet_widget.dart';
import '../support/wallet_account_test_container.dart';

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
  var requests = 0;
  AccountAddress? requested;

  @override
  Future<PrivateKey> export(AccountAddress address) {
    requests++;
    requested = address;
    return result.future;
  }
}

class _KeypairFileSaver implements KeypairFileSaver {
  final requests = <(AccountAddress, PrivateKey)>[];
  var result = Completer<bool>();

  @override
  Future<bool> save(AccountAddress address, PrivateKey privateKey) {
    requests.add((address, privateKey));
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
  for (final (width, dialogWidth) in [(390.0, 342.0), (800.0, 560.0)]) {
    testWidgets(
      'masks authenticated exports until explicitly revealed at width $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final repository = TestWalletAccountRepository();
        final id = MnemonicId(Uint8List(16));
        final address = AccountAddress(Uint8List(32));
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(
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
        final files = _KeypairFileSaver();
        final save = find.widgetWithText(TextButton, 'Save keypair JSON');
        final container = await walletAccountTestContainer(
          repository: repository,
          clipboard: clipboard,
          mnemonicExporter: mnemonics,
          privateKeyExporter: keys,
          keypairFileSaver: files,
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
          if (label != 'Export mnemonic') {
            final parent = find.widgetWithText(
              ListTile,
              base58.encode(address.bytes),
            );
            await tester.tap(
              find.descendant(
                of: parent,
                matching: find.byIcon(Icons.more_vert),
              ),
            );
            await tester.pumpAndSettle();
            if (width == 390) {
              expect(find.widgetWithText(BottomSheet, label), findsOneWidget);
            } else {
              expect(
                find.widgetWithText(MenuItemButton, label),
                findsOneWidget,
              );
            }
          }
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsNothing);
        }

        final dialogSurface = find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first;

        Future<void> toggle(String label) async {
          expect(tester.getSize(dialogSurface).width, dialogWidth);
          final button = find.ancestor(
            of: find.byTooltip(label),
            matching: find.byType(IconButton),
          );
          final selected = label.startsWith('Hide');
          expect(tester.widget<IconButton>(button).isSelected, selected);
          final icon = selected
              ? Icons.visibility
              : Icons.visibility_off_outlined;
          final glyph = find.descendant(
            of: button,
            matching: find.byIcon(icon),
          );
          final colors = Theme.of(tester.element(button)).colorScheme;
          final iconText = tester.widget<RichText>(
            find.descendant(of: glyph, matching: find.byType(RichText)),
          );
          expect(
            iconText.text.style?.color,
            selected ? colors.onSecondary : colors.onSecondaryContainer,
            reason: label,
          );
          final surface = tester.widget<Material>(
            find.descendant(of: button, matching: find.byType(Material)).first,
          );
          expect(
            surface.color,
            selected ? colors.secondary : colors.secondaryContainer,
          );
          expect(
            surface.shape,
            selected ? isA<RoundedRectangleBorder>() : isA<StadiumBorder>(),
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(tester.getSize(dialogSurface).width, dialogWidth);
        }

        Future<void> backgroundAndResume() async {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          await tester.pump();
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pumpAndSettle();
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
        expect(save, findsNothing);
        expect(find.byType(Chip), findsNWidgets(words.length));
        final maskedWord = find.widgetWithText(Chip, '1. ••••••');
        expect(tester.getSize(maskedWord).height, 32);
        final surface = tester.widget<Material>(
          find.descendant(of: maskedWord, matching: find.byType(Material)),
        );
        expect(
          (surface.shape! as RoundedRectangleBorder).borderRadius,
          BorderRadius.circular(12),
        );
        expect(find.widgetWithText(Chip, '24. ••••••'), findsOneWidget);
        expect(find.textContaining('word'), findsNothing);
        expect(find.bySemanticsLabel(RegExp(r'word\d+')), findsNothing);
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
        expect(find.textContaining('word'), findsNothing);
        await toggle('Show mnemonic');
        expect(find.widgetWithText(Chip, '1. word1'), findsOneWidget);
        expect(find.widgetWithText(Chip, '24. word24'), findsOneWidget);
        tester.view.physicalSize = Size(width, 480);
        await tester.pumpAndSettle();
        final hide = find.byTooltip('Hide mnemonic');
        final title = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Mnemonic'),
        );
        final copy = find.widgetWithText(TextButton, 'Copy');
        final titleRect = tester.getRect(title);
        final hideRect = tester.getRect(hide);
        final copyRect = tester.getRect(copy);
        final firstWord = find.text('1. word1');
        final initialWordY = tester.getTopLeft(firstWord).dy;
        await tester.drag(firstWord, const Offset(0, -320));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(firstWord).dy, lessThan(initialWordY));
        expect(tester.getRect(title), titleRect);
        expect(tester.getRect(hide), hideRect);
        expect(tester.getRect(copy), copyRect);
        await toggle('Hide mnemonic');
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        expect(find.textContaining('word'), findsNothing);
        await toggle('Show mnemonic');
        await backgroundAndResume();
        expect(find.textContaining('word'), findsNothing);
        await toggle('Show mnemonic');
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(notification, findsNothing);

        mnemonics.result = Completer<Mnemonic>();
        await choose('Export mnemonic');
        mnemonics.result.complete(Mnemonic(words));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Show mnemonic'), findsOneWidget);
        expect(find.textContaining('word'), findsNothing);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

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
        expect(save, findsNothing);
        keys.result.complete(const PrivateKey('testBase58Key'));
        await tester.pumpAndSettle();
        expect(find.text('••••••••••••'), findsOneWidget);
        expect(find.text('testBase58Key'), findsNothing);
        expect(find.bySemanticsLabel(RegExp('testBase58Key')), findsNothing);
        expect(save, findsOneWidget);
        expect(files.requests, isEmpty);
        await tester.tap(save);
        await tester.pump();
        expect(tester.widget<TextButton>(save).onPressed, isNull);
        expect(files.requests, [(address, const PrivateKey('testBase58Key'))]);
        files.result.complete(false);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);

        files.result = Completer<bool>();
        await tester.tap(save);
        files.result.completeError(const KeypairFileSaverException());
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(SnackBar, 'Could not save the keypair JSON.'),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        files.result = Completer<bool>();
        await tester.tap(save);
        files.result.complete(true);
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(SnackBar, 'Keypair JSON saved.'),
          findsOneWidget,
        );
        expect(keys.requests, 1);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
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
        expect(find.text('testBase58Key'), findsNothing);
        await toggle('Show private key');
        expect(find.text('testBase58Key'), findsOneWidget);
        await toggle('Hide private key');
        expect(find.text('testBase58Key'), findsNothing);
        await toggle('Show private key');
        await backgroundAndResume();
        expect(find.text('testBase58Key'), findsNothing);
        expect(find.byTooltip('Show private key'), findsOneWidget);
        expect(keys.requests, 1);
      },
    );
  }
}
