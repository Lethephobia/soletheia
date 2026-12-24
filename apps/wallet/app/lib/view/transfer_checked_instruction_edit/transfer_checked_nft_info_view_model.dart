import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/token_metadata_view_model.dart';

part 'transfer_checked_nft_info_view_model.g.dart';

/// Only resolve off-chain display fields for the selected NFT.
@riverpod
TokenDisplayInfo transferCheckedNftInfoViewModel(Ref ref, Nft nft) {
  final uri = nft.uri;
  final name = nft.name?.value.trim();
  final symbol = nft.symbol?.value.trim();
  final needsName = name == null || name.isEmpty;
  final needsSymbol = symbol == null || symbol.isEmpty;
  final metadata =
      uri != null && (needsName || needsSymbol || nft.image == null)
      ? ref.watch(tokenMetadataViewModelProvider(uri)).metadata
      : null;
  return TokenDisplayInfo(
    name: needsName ? metadata?.name : nft.name,
    symbol: needsSymbol ? metadata?.symbol : nft.symbol,
    image: nft.image ?? metadata?.image,
  );
}
