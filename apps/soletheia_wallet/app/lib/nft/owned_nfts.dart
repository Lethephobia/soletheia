import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/no_retry.dart';
import '../token/token_owner_query.dart';
import 'nft_reader.dart';

part 'owned_nfts.g.dart';

@Riverpod(retry: noRetry)
Stream<List<Nft>> ownedNfts(Ref ref, TokenOwnerQuery query) {
  return ref.watch(nftReaderProvider(query.endpoint)).watchByOwner(query.owner);
}
