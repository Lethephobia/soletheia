import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'exports and reimports both secrets after device authentication',
    (tester) async {
      await initializeRust();
      const deleter = RustAccountKeyDeleter();
      const passphrase = MnemonicPassphrase('export test');
      final path = DerivationPath.parse("m/44'/501'/0'/0'");
      final account = await const RustMnemonicAccountKeyCreator().create(
        wordlist: MnemonicWordlist.english,
        mode: const MnemonicAccountCreationMode.random(
          MnemonicWordCount.words12,
        ),
        passphrase: passphrase,
        derivationPath: path,
      );
      Future<void> deleteOriginal() {
        return deleter.delete(
          account.address,
          unusedMnemonic: account.mnemonicId,
        );
      }

      addTearDown(deleteOriginal);
      final mnemonic = await const RustMnemonicExporter().export(
        account.mnemonicId,
      );
      final key = await const RustPrivateKeyExporter().export(account.address);
      await deleteOriginal();

      final imported = await const RustMnemonicAccountKeyImporter().import(
        phrase: mnemonic.words.join(' '),
        passphrase: passphrase,
        derivationPath: path,
      );
      Future<void> deleteImported() {
        return deleter.delete(
          imported.address,
          unusedMnemonic: imported.mnemonicId,
        );
      }

      addTearDown(deleteImported);
      expect(imported.address, account.address);
      await deleteImported();
      final address = await const RustPrivateKeyAccountKeyImporter().import(
        privateKey: key.base58,
      );
      addTearDown(() => deleter.delete(address));
      expect(address, account.address);
    },
  );
}
