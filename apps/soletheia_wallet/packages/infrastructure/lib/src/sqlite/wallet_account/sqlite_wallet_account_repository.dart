import 'package:application/application.dart';
import 'package:drift/drift.dart';

import '../unit_of_work.dart';
import '../wallet_database.dart';

/// Stores account metadata in the local wallet database.
class SqliteWalletAccountRepository implements WalletAccountRepository {
  SqliteWalletAccountRepository(this._db);

  final WalletDatabase _db;

  @override
  Stream<List<WalletAccount>> watchAll() {
    final query = _db.select(_db.walletAccounts)
      ..orderBy([(row) => OrderingTerm.asc(row.address)]);
    return query.map((row) {
      return WalletAccount(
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
  Future<void> save(UnitOfWork uow, WalletAccount walletAccount) async {
    SqliteUnitOfWorkFactory.check(uow, _db);
    await _db
        .into(_db.walletAccounts)
        .insertOnConflictUpdate(
          WalletAccountsCompanion.insert(
            address: walletAccount.address.bytes,
            mnemonicId: Value(
              walletAccount.mnemonicDerivation?.mnemonicId.bytes,
            ),
            derivationPath: Value(
              walletAccount.mnemonicDerivation?.derivationPath.value,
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
      _db.walletAccounts,
    )..where((row) => row.address.equals(address.bytes))).goAndReturn();
    if (removed.isEmpty) throw const WalletAccountNotFoundException();
    final id = removed.single.mnemonicId;
    MnemonicId? unusedMnemonic;
    if (id != null) {
      final shared =
          await (_db.select(_db.walletAccounts)
                ..where((row) => row.mnemonicId.equals(id))
                ..limit(1))
              .getSingleOrNull();
      if (shared == null) unusedMnemonic = MnemonicId(id);
    }
    final remaining = await (_db.select(
      _db.walletAccounts,
    )..limit(1)).getSingleOrNull();

    return (unusedMnemonic: unusedMnemonic, isEmpty: remaining == null);
  }
}
