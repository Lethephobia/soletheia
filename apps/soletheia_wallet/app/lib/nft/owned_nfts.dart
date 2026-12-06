import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'nft_reader.dart';

part 'owned_nfts.g.dart';

@Riverpod(retry: noRetry)
Stream<List<Nft>> ownedNfts(Ref ref, WalletAccountNetworkQuery query) {
  final reader = ref.watch(nftReaderProvider(query.endpoint));
  return watchWithRetry(() => reader.watchByOwner(query.address));
}
