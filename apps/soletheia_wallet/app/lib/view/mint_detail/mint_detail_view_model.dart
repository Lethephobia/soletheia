import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network/cluster_progress.dart';
import '../../token/token_metadata_view_model.dart';
import 'mint_detail_view_state.dart';

part 'mint_detail_view_model.g.dart';

@riverpod
MintDetailViewState mintDetailViewModel(Ref ref, MintAccount mint) {
  final metadata = mint.metadata;
  final inline = mint.extensionOf(MintExtensionType.tokenMetadata)?.value;
  final inlineMetadata = inline is MintExtensionTokenMetadata ? inline : null;
  final inlineUri = inlineMetadata?.uri;
  final uri = metadata?.uri ?? inlineUri;
  final offchain = uri == null
      ? null
      : ref.watch(
          tokenMetadataViewModelProvider(uri).select((state) => state.metadata),
        );
  // Keep a separate inline document subscribed when its sliver scrolls away.
  if (inlineUri != null && inlineUri != uri) {
    ref.watch(tokenMetadataViewModelProvider(inlineUri));
  }
  final feeConfig = mint
      .extensionOf(MintExtensionType.transferFeeConfig)
      ?.value;
  return MintDetailViewState(
    currentEpoch: feeConfig is MintExtensionTransferFeeConfig
        ? ref.watch(
            clusterProgressProvider.select((progress) {
              return switch (progress) {
                AsyncData(isLoading: false, :final value) => value.currentEpoch,
                AsyncLoading() || AsyncError() || AsyncData() => null,
              };
            }),
          )
        : null,
    additionalMetadata:
        metadata != null &&
            (inlineMetadata == null ||
                metadata.source.address != mint.address.value)
        ? metadata.additionalMetadata
        : const TokenAdditionalMetadata.empty(),
    offchain: offchain,
  );
}
