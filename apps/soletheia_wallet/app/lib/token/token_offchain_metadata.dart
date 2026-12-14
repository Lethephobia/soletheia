import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import '../retry/retry_read.dart';
import 'token_offchain_metadata_reader.dart';

part 'token_offchain_metadata.g.dart';

@Riverpod(retry: retryRead)
Future<TokenOffchainMetadata> tokenOffchainMetadata(
  Ref ref,
  TokenMetadataUri uri,
) {
  ref.watch(currentClusterProvider).requireValue;
  ref.watch(currentRpcEndpointProvider).requireValue;
  return ref.watch(tokenOffchainMetadataReaderProvider).read(uri);
}
