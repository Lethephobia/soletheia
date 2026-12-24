import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'nft_reader.dart';

part 'owned_nfts.g.dart';

@Riverpod(retry: noRetry)
Stream<List<Nft>> ownedNfts(
  Ref ref,
  WalletAccountNetworkQuery query,
  AccountAddress owner,
) {
  final current = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (current != query) {
    return const Stream.empty();
  }
  final reader = ref.watch(nftReaderProvider);
  return watchWithRetry(() => reader.watchByOwner(owner));
}
