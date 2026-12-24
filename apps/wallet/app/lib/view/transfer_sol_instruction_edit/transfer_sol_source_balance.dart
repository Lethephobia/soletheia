import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/sol_balance.dart';
import '../../wallet_account/current_wallet_account_network_query.dart';

part 'transfer_sol_source_balance.g.dart';

@riverpod
AsyncValue<Lamports>? transferSolSourceBalance(Ref ref, AccountAddress source) {
  final query = ref.watch(currentWalletAccountNetworkQueryProvider).value;
  if (query == null || query.address != source) return null;
  return ref.watch(solBalanceProvider(query, source));
}
