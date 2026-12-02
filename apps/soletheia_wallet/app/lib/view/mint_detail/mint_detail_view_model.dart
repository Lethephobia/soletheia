import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/token_offchain_metadata.dart';
import '../token_holding_detail/token_holding_detail_view_model.dart';
import 'mint_detail_view_state.dart';

part 'mint_detail_view_model.g.dart';

@riverpod
MintDetailViewState mintDetailViewModel(Ref ref, String mint) {
  final account = ref.watch(
    tokenHoldingDetailViewModelProvider(mint)
        .select((detail) => detail?.holding.mintAccount),
  );
  final metadata = account?.metadata;
  final inline = account?.extensionOf(MintExtensionType.tokenMetadata)?.value;
  final inlineMetadata = inline is MintExtensionMetadata ? inline : null;
  final uri = metadata?.uri ?? inlineMetadata?.uri;
  return MintDetailViewState(
    additionalMetadata:
        metadata != null &&
            (inlineMetadata == null ||
                metadata.source.address != account?.address.value)
        ? metadata.additionalMetadata
        : const TokenAdditionalMetadata.empty(),
    offchain: uri == null
        ? null
        : ref.watch(tokenOffchainMetadataProvider(uri)).value,
  );
}
