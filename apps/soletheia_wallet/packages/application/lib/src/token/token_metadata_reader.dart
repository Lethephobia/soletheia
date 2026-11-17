import 'mint_account_address.dart';
import 'token_metadata.dart';

abstract interface class TokenMetadataReader {
  /// Emits snapshots keyed by mint. Mints without metadata are omitted.
  Stream<Map<MintAccountAddress, TokenMetadata>> watch(
    Set<MintAccountAddress> mints,
  );
}
