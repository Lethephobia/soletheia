import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import 'instruction_mint.dart';

part 'instruction_mints.g.dart';

@riverpod
FutureOr<List<InstructionMint>> instructionMints(
  Ref ref, {
  required bool includeFrozen,
}) {
  final query = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (query == null) return const [];
  final holdings = ref
      .watch(fungibleTokenHoldingsProvider(query, query.address, all: true))
      .requireValue
      .entries;
  final mints = {for (final holding in holdings) holding.mintAccount};
  if (mints.isEmpty) return const [];
  final infos = ref
      .watch(
        tokenDisplayInfosProvider(TokenDisplayInfoQuery(query.cluster, mints)),
      )
      .value;
  final sources = <InstructionMint>[];
  for (final holding in holdings) {
    final mint = holding.mintAccount;
    final accounts = holding.accounts.where((account) {
      return account.owner == query.address &&
          account.program == mint.program &&
          account.mint == mint.address &&
          (includeFrozen || !account.frozen);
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
