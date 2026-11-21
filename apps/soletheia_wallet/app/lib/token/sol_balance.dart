import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'no_retry.dart';
import 'sol_balance_reader.dart';
import 'token_balance_query.dart';

part 'sol_balance.g.dart';

// The reader keeps polling and listening for updates after a stream error.
@Riverpod(retry: noRetry)
Stream<Lamports> solBalance(Ref ref, TokenBalanceQuery query) {
  return ref.watch(solBalanceReaderProvider(query.endpoint)).watch(query.owner);
}
