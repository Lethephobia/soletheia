import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/account_network_query.dart';
import '../token/no_retry.dart';
import 'nft_reader.dart';

part 'owned_nfts.g.dart';

@Riverpod(retry: noRetry)
Stream<List<Nft>> ownedNfts(Ref ref, AccountNetworkQuery query) {
  return ref
      .watch(nftReaderProvider(query.endpoint))
      .watchByOwner(query.address);
}
