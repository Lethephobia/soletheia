import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import '../retry/retry_read.dart';
import 'token_offchain_metadata_reader.dart';

part 'token_offchain_metadata.g.dart';

@Riverpod(retry: retryRead)
Future<TokenOffchainMetadata> tokenOffchainMetadata(
  Ref ref,
  TokenMetadataUri uri,
) {
  final cluster = ref.watch(currentClusterProvider).requireValue;
  return ref.watch(tokenOffchainMetadataReaderProvider(cluster)).read(uri);
}
