import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/token_offchain_metadata.dart';
import '../token_holding_detail/token_holding_detail_view_model.dart';

part 'mint_detail_view_model.g.dart';

@riverpod
String? mintDetailViewModel(Ref ref, String mint) {
  final uri = ref.watch(
    tokenHoldingDetailViewModelProvider(mint)
        .select((detail) => detail?.holding.mintAccount.metadata?.uri),
  );
  if (uri == null) return null;
  final description = ref
      .watch(tokenOffchainMetadataProvider(uri))
      .value
      ?.description
      ?.value;
  return description == null || description.trim().isEmpty ? null : description;
}
