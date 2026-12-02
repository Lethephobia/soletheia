import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/mnemonic.dart';
import 'package:application/wallet_account.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:test/test.dart';

void main() {
  test(
    'reads wallet accounts stored under the original SQL table name',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'wallet-account-schema',
      );
      addTearDown(() => root.delete(recursive: true));
      final database = WalletDatabase(directory: root);
      addTearDown(database.close);
      final address = AccountAddress(Uint8List(32)..last = 1);
      await database.customStatement(
        'INSERT INTO accounts (address) VALUES (?)',
        [address.bytes],
      );

      expect(await SqliteWalletAccountRepository(database).watchAll().first, [
        WalletAccount(address: address),
      ]);
    },
  );

  test('rejects writes with an expired or foreign unit of work', () async {
    final root = await Directory.systemTemp.createTemp('wallet-uow-test');
    addTearDown(() => root.delete(recursive: true));
    final database = WalletDatabase(directory: root);
    addTearDown(database.close);
    final otherDatabase = WalletDatabase(directory: root);
    addTearDown(otherDatabase.close);
    final repository = SqliteWalletAccountRepository(database);
    final otherRepository = SqliteWalletAccountRepository(otherDatabase);
    final factory = SqliteUnitOfWorkFactory(database);
    final walletAccount = WalletAccount(address: AccountAddress(Uint8List(32)));

    final expired = await factory.run((uow) async {
      await expectLater(
        otherRepository.save(uow, walletAccount),
        throwsStateError,
      );
      return uow;
    });
    await expectLater(
      repository.save(expired, walletAccount),
      throwsStateError,
    );
    expect(await repository.watchAll().first, isEmpty);
  });

  test(
    'watches account inserts and updates and persists them across a restart',
    () async {
      final root = await Directory.systemTemp.createTemp('wallet-db-test');
      addTearDown(() => root.delete(recursive: true));
      final derivation = MnemonicDerivation(
        mnemonicId: MnemonicId(Uint8List(16)),
        derivationPath: DerivationPath.parse('m/44/501/0/0'),
      );
      final walletAccount = WalletAccount(
        address: AccountAddress(Uint8List(32)),
        mnemonicDerivation: derivation,
      );
      final updated = walletAccount.copyWith(mnemonicDerivation: null);
      final other = WalletAccount(
        address: AccountAddress(Uint8List(32)..[0] = 1),
      );
      final database = WalletDatabase(directory: root);
      final repo = SqliteWalletAccountRepository(database);
      final factory = SqliteUnitOfWorkFactory(database);
      final stream = StreamIterator(repo.watchAll());
      try {
        expect(await stream.moveNext(), isTrue);
        expect(stream.current, isEmpty);
        await factory.run((uow) => repo.save(uow, walletAccount));
        expect(await stream.moveNext(), isTrue);
        expect(stream.current, [walletAccount]);
        await factory.run((uow) => repo.save(uow, updated));
        expect(await stream.moveNext(), isTrue);
        expect(stream.current, [updated]);
        await factory.run((uow) => repo.save(uow, other));
      } finally {
        await stream.cancel();
        await database.close();
      }
      final reopenedDb = WalletDatabase(directory: root);
      final reopened = SqliteWalletAccountRepository(reopenedDb);
      addTearDown(reopenedDb.close);
      expect(await reopened.watchAll().first, [updated, other]);
    },
  );

  test(
    'deletes only unshared secrets and can retry after a Keychain failure',
    () async {
      final root = await Directory.systemTemp.createTemp('wallet-delete-test');
      addTearDown(() => root.delete(recursive: true));
      final derivation = MnemonicDerivation(
        mnemonicId: MnemonicId(Uint8List(16)),
        derivationPath: DerivationPath.parse('m/44/501/0/0'),
      );
      final first = WalletAccount(
        address: AccountAddress(Uint8List(32)),
        mnemonicDerivation: derivation,
      );
      final second = first.copyWith(
        address: AccountAddress(Uint8List(32)..[0] = 1),
      );
      final database = WalletDatabase(directory: root);
      final repo = SqliteWalletAccountRepository(database);
      final factory = SqliteUnitOfWorkFactory(database);
      final keys = _TestKeys()..fail = true;
      final deleter = DefaultWalletAccountDeleter(keys, repo, factory);
      addTearDown(database.close);
      await factory.run((uow) => repo.save(uow, first));
      await factory.run((uow) => repo.save(uow, second));
      await expectLater(deleter.delete(first.address), throwsException);
      expect(await repo.watchAll().first, containsAll([first, second]));
      keys.fail = false;
      expect(await deleter.delete(first.address), isFalse);
      expect(await repo.watchAll().first, [second]);
      expect(await deleter.delete(second.address), isTrue);
      expect(await repo.watchAll().first, isEmpty);
      expect(keys.calls, [
        (first.address, null),
        (first.address, null),
        (second.address, derivation.mnemonicId),
      ]);
    },
  );

  test(
    'the initial schema rejects an incomplete mnemonic derivation',
    () async {
      final root = await Directory.systemTemp.createTemp('wallet-db-test');
      addTearDown(() => root.delete(recursive: true));
      final db = WalletDatabase(directory: root);
      addTearDown(db.close);
      for (final values in [
        [Uint8List(16), null],
        [null, 'm/44/501/0/0'],
      ]) {
        await expectLater(
          db.customStatement(
            'INSERT INTO accounts (address, mnemonic_id, derivation_path) VALUES (?, ?, ?)',
            [Uint8List(32), ...values],
          ),
          throwsA(
            predicate((e) => e.toString().contains('CHECK constraint failed')),
          ),
        );
      }
    },
  );
}

class _TestKeys implements WalletAccountKeyDeleter {
  final calls = <(AccountAddress, MnemonicId?)>[];
  var fail = false;

  @override
  Future<void> delete(
    AccountAddress address, {
    MnemonicId? unusedMnemonic,
  }) async {
    calls.add((address, unusedMnemonic));
    if (fail) throw Exception('Keychain unavailable');
  }
}
