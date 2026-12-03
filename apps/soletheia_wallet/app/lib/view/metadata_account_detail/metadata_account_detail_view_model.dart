import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token_holding_detail/token_holding_detail_view_model.dart';

part 'metadata_account_detail_view_model.g.dart';

@riverpod
TokenMetadata? metadataAccountDetailViewModel(
  Ref ref,
  String mint,
  String metadataAddress,
) {
  final metadata = ref.watch(
    tokenHoldingDetailViewModelProvider(mint)
        .select((detail) => detail?.holding.mintAccount.metadata),
  );
  if (metadata == null ||
      metadata.source.address.toBase58() != metadataAddress) {
    return null;
  }
  return metadata;
}
