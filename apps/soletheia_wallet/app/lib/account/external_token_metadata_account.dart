import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import '../retry/retry_read.dart';
import 'account_reader.dart';

part 'external_token_metadata_account.g.dart';

@Riverpod(retry: retryRead)
Future<TokenMetadataAccount?> externalTokenMetadataAccount(
  Ref ref,
  OtherDataAccount account,
) {
  ref.watch(currentClusterProvider).requireValue;
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  return ref
      .watch(accountReaderProvider(endpoint))
      .readExternalMetadata(account);
}
