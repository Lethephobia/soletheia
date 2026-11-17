import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'token_metadata_source.freezed.dart';

@freezed
sealed class TokenMetadataSource with _$TokenMetadataSource {
  const factory TokenMetadataSource.metadataPointer({
    required AccountAddress address,
    required AccountAddress ownerProgramId,
  }) = MetadataPointerSource;

  const factory TokenMetadataSource.metaplex({
    required AccountAddress address,
  }) = MetaplexSource;
}
