import 'dart:io';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:test/test.dart';

void main() {
  test(
    'verifies against the same mnemonic and retries only the SQLite write',
    () async {
      final dir = await Directory.systemTemp.createTemp('mnemonic-derive-test');
      addTearDown(() => dir.delete(recursive: true));
      final database = WalletDatabase(directory: dir);
      addTearDown(database.close);
      final repo = SqliteWalletAccountRepository(database);
      final factory = SqliteUnitOfWorkFactory(database);
      final id = MnemonicId(Uint8List(16));
      final existingPath = DerivationPath.parse('m/44/501/2/0');
      final newPath = DerivationPath.parse('m/44/501/3/0');
      final existing = WalletAccount(
        address: AccountAddress(Uint8List(32)..[0] = 2),
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: id,
          derivationPath: existingPath,
        ),
      );
      final other = WalletAccount(address: AccountAddress(Uint8List(32)));
      final keys = _Keys();
      final service = DefaultMnemonicWalletAccountDeriver(keys, repo, factory);
      const passphrase = MnemonicPassphrase('test');

      await factory.run((uow) => repo.save(uow, other));
      await expectLater(
        service.derive(
          mnemonicId: id,
          passphrase: passphrase,
          derivationPath: newPath,
        ),
        throwsA(isA<WalletAccountNotFoundException>()),
      );
      expect(keys.calls, isEmpty);

      await factory.run((uow) => repo.save(uow, existing));
      await database.customStatement(
        "CREATE TRIGGER fail_insert BEFORE INSERT ON accounts BEGIN SELECT RAISE(ABORT, 'test'); END",
      );
      final expected = WalletAccount(
        address: keys.address,
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: id,
          derivationPath: newPath,
        ),
      );
      await expectLater(
        service.derive(
          mnemonicId: id,
          passphrase: passphrase,
          derivationPath: newPath,
        ),
        throwsA(
          isA<MnemonicWalletAccountDeriverException>().having(
            (e) => e.walletAccount,
            'account',
            expected,
          ),
        ),
      );
      await database.customStatement('DROP TRIGGER fail_insert');
      await service.retrySave(expected);
      expect(
        await repo.watchAll().first,
        unorderedEquals([other, existing, expected]),
      );
      expect(keys.calls, [
        (id, passphrase, existing.address, existingPath, newPath),
      ]);
    },
  );
}

final class _Keys implements MnemonicWalletAccountKeyDeriver {
  final address = AccountAddress(Uint8List(32)..[0] = 3);
  final calls =
      <
        (
          MnemonicId,
          MnemonicPassphrase,
          AccountAddress,
          DerivationPath,
          DerivationPath,
        )
      >[];

  @override
  Future<AccountAddress> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required AccountAddress existingAddress,
    required DerivationPath existingPath,
    required DerivationPath newPath,
  }) async {
    calls.add((mnemonicId, passphrase, existingAddress, existingPath, newPath));
    return address;
  }
}
