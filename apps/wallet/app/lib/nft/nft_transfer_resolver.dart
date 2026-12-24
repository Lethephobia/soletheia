import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'nft_transfer_resolver.g.dart';

@riverpod
NftTransferResolver nftTransferResolver(Ref ref) {
  return const DefaultNftTransferResolver();
}
