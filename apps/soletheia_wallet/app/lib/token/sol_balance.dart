import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'sol_balance_reader.dart';

part 'sol_balance.g.dart';

@riverpod
Stream<Lamports> solBalance(
  Ref ref,
  RpcEndpoint endpoint,
  AccountAddress owner,
) {
  return ref.watch(solBalanceReaderProvider(endpoint)).watch(owner);
}
