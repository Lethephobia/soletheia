import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'token_offchain_metadata.dart';

part 'token_metadata_view_model.g.dart';

@riverpod
({TokenOffchainMetadata? metadata, bool isRetrying}) tokenMetadataViewModel(
  Ref ref,
  TokenMetadataUri uri,
) {
  final result = ref.watch(tokenOffchainMetadataProvider(uri));
  final metadata = switch (result) {
    AsyncData(isLoading: false, :final value) => value,
    AsyncData() || AsyncError() || AsyncLoading() => null,
  };
  return (metadata: metadata, isRetrying: result.retrying);
}
