import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_rpc_endpoint.dart';
import '../token/no_retry.dart';
import 'account_reader.dart';

part 'account.g.dart';

@Riverpod(retry: noRetry)
Stream<Account?> account(Ref ref, String address) {
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(accountReaderProvider(endpoint));
  return reader.watchByAddress(AccountAddress.fromBase58(address));
}
