import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import 'account_watch_batch.dart';

part 'account.g.dart';

@Riverpod(retry: noRetry)
Stream<Account?> account(Ref ref, String address) {
  return ref
      .watch(accountWatchBatchProvider)
      .watch(AccountAddress.fromBase58(address));
}
