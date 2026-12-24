import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'token_metadata_source.freezed.dart';

@freezed
sealed class TokenMetadataSource with _$TokenMetadataSource {
  static const metaplexProgramId =
      'metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s';

  const factory TokenMetadataSource.metadataPointer({
    required AccountAddress address,
    required AccountAddress owner,
  }) = MetadataPointerSource;

  /// Metadata returned directly by an SPL Token Metadata Interface program.
  const factory TokenMetadataSource.emit({
    required AccountAddress address,
    required AccountAddress owner,
  }) = EmitSource;

  const factory TokenMetadataSource.metaplex({
    required AccountAddress address,
    required AccountAddress owner,
  }) = MetaplexSource;
}
