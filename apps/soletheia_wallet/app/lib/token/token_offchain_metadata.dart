import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'token_offchain_metadata_reader.dart';

part 'token_offchain_metadata.g.dart';

@Riverpod(retry: _noRetry)
Future<TokenOffchainMetadata> tokenOffchainMetadata(
  Ref ref,
  TokenMetadataUri uri,
) {
  return ref.watch(tokenOffchainMetadataReaderProvider).read(uri);
}

Duration? _noRetry(int count, Object error) => null;
