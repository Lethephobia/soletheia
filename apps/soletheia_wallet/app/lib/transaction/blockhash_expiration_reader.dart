import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'blockhash_expiration_reader.g.dart';

@riverpod
BlockhashExpirationReader blockhashExpirationReader(Ref ref) {
  return JsonRpcBlockhashExpirationReader(
    client: ref.watch(jsonRpcClientProvider),
  );
}
