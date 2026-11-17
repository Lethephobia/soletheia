import 'mint_account.dart';
import 'mint_account_address.dart';

abstract interface class MintAccountReader {
  /// Emits snapshots keyed by mint. Missing mint accounts are omitted.
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  );
}
