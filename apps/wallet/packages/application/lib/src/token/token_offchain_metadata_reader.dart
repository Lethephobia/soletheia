import 'token_metadata_uri.dart';
import 'token_offchain_metadata.dart';

abstract interface class TokenOffchainMetadataReader {
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri);
}
