import '../network/cluster.dart';
import 'mint_account_address.dart';
import 'token_registry_entry.dart';

abstract interface class TokenRegistry {
  /// Looks up registered mints on [cluster]. Unlisted mints are omitted.
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  );
}
