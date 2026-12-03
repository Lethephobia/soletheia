import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_rpc_endpoint.dart';
import 'mint_account_reader.dart';
import 'no_retry.dart';

part 'mint_account.g.dart';

@Riverpod(retry: noRetry)
Stream<MintAccount?> mintAccount(Ref ref, MintAccountAddress address) {
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(mintAccountReaderProvider(endpoint));
  return reader.watchMany({address}).map((accounts) => accounts[address]);
}
