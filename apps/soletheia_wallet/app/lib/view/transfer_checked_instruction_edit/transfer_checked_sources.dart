import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token.dart';
import '../../wallet_account/current_wallet_account_network_query.dart';
import 'transfer_checked_source.dart';

part 'transfer_checked_sources.g.dart';

@riverpod
FutureOr<List<TransferCheckedSource>> transferCheckedSources(Ref ref) {
  final query = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (query == null) return const [];
  final holdings = ref.watch(fungibleTokenHoldingsProvider(query)).requireValue;
  final mints = {for (final holding in holdings) holding.mintAccount};
  if (mints.isEmpty) return const [];
  final infos = ref
      .watch(
        tokenDisplayInfosProvider(TokenDisplayInfoQuery(query.cluster, mints)),
      )
      .value;
  final sources = <TransferCheckedSource>[];
  for (final holding in holdings) {
    final mint = holding.mintAccount;
    final accounts = holding.accounts.where((account) {
      return account.owner == query.address &&
          account.program == mint.program &&
          account.mint == mint.address &&
          !account.frozen;
    }).toList();
    if (accounts.isEmpty) continue;
    sources.add((
      mint: mint,
      accounts: accounts,
      info:
          infos?[mint.address] ??
          TokenDisplayInfo(
            name: mint.metadata?.name,
            symbol: mint.metadata?.symbol,
          ),
    ));
  }
  return sources;
}
