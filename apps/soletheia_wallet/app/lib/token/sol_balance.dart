import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'no_retry.dart';
import 'sol_balance_reader.dart';
import '../account/account_network_query.dart';

part 'sol_balance.g.dart';

// The reader keeps polling and listening for updates after a stream error.
@Riverpod(retry: noRetry)
Stream<Lamports> solBalance(Ref ref, AccountNetworkQuery query) {
  return ref
      .watch(solBalanceReaderProvider(query.endpoint))
      .watch(query.address);
}
