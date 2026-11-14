import 'package:application/application.dart';
import 'package:drift/drift.dart';

import '../unit_of_work.dart';
import '../wallet_database.dart';

/// Stores account metadata in the local wallet database.
class SqliteAccountRepository implements AccountRepository {
  SqliteAccountRepository(this._db);

  final WalletDatabase _db;

  @override
  Stream<List<Account>> watchAll() {
    final query = _db.select(_db.accounts)
      ..orderBy([(row) => OrderingTerm.asc(row.address)]);
    return query.map((row) {
      return Account(
        address: AccountAddress(row.address),
        mnemonicDerivation: row.mnemonicId == null
            ? null
            : MnemonicDerivation(
                mnemonicId: MnemonicId(row.mnemonicId!),
                derivationPath: DerivationPath.parse(row.derivationPath!),
              ),
      );
    }).watch();
  }

  @override
  Future<void> save(UnitOfWork uow, Account account) async {
    SqliteUnitOfWorkFactory.check(uow, _db);
    await _db
        .into(_db.accounts)
        .insertOnConflictUpdate(
          AccountsCompanion.insert(
            address: account.address.bytes,
            mnemonicId: Value(account.mnemonicDerivation?.mnemonicId.bytes),
            derivationPath: Value(
              account.mnemonicDerivation?.derivationPath.value,
            ),
          ),
        );
  }

  @override
  Future<({MnemonicId? unusedMnemonic, bool isEmpty})> delete(
    UnitOfWork uow,
    AccountAddress address,
  ) async {
    SqliteUnitOfWorkFactory.check(uow, _db);
    final removed = await (_db.delete(
      _db.accounts,
    )..where((row) => row.address.equals(address.bytes))).goAndReturn();
    if (removed.isEmpty) throw const AccountNotFoundException();
    final id = removed.single.mnemonicId;
    MnemonicId? unusedMnemonic;
    if (id != null) {
      final shared =
          await (_db.select(_db.accounts)
                ..where((row) => row.mnemonicId.equals(id))
                ..limit(1))
              .getSingleOrNull();
      if (shared == null) unusedMnemonic = MnemonicId(id);
    }
    final remaining = await (_db.select(
      _db.accounts,
    )..limit(1)).getSingleOrNull();

    return (unusedMnemonic: unusedMnemonic, isEmpty: remaining == null);
  }
}
