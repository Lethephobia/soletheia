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

void main() {
  testWidgets(
    'reveals each secret only after its export succeeds on the active detail',
    (tester) async {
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
      final keys = _PrivateKeyExporter();
      final container = await accountTestContainer(
        repository: repository,
        mnemonicExporter: mnemonics,
        privateKeyExporter: keys,
      );
      await tester.pumpWalletWidget(
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final group =
          '/tokens/settings/accounts/mnemonics/${base58.encode(id.bytes)}';
      router.go(group);
      await tester.pumpAndSettle();

      Future<void> choose(String label) async {
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      }

      await choose('Export mnemonic');
      expect(mnemonics.requested, id);
      mnemonics.result.completeError(const SecretExportCanceledException());
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);

      mnemonics.result = Completer<Mnemonic>();
      await choose('Export mnemonic');
      mnemonics.result.completeError(
        const SecretExportStorageException(-25308),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Keychain could not read the secret (OSStatus -25308).'),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsNothing);

      mnemonics.result = Completer<Mnemonic>();
      await choose('Export mnemonic');
      mnemonics.result.complete(Mnemonic(['first', 'second']));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AlertDialog, 'first second'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      mnemonics.result = Completer<Mnemonic>();
      await choose('Export mnemonic');
      router.go('$group/${base58.encode(address.bytes)}');
      await tester.pumpAndSettle();
      mnemonics.result.complete(Mnemonic(['stale']));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await choose('Export private key');
      expect(keys.requested, address);
      keys.result.complete(const PrivateKey('testBase58Key'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AlertDialog, 'testBase58Key'), findsOneWidget);
    },
  );
}
