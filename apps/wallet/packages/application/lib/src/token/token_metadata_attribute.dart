import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_trait_type.dart';
import 'token_trait_value.dart';

part 'token_metadata_attribute.freezed.dart';

@freezed
sealed class TokenMetadataAttribute with _$TokenMetadataAttribute {
  const factory TokenMetadataAttribute({
    required TokenTraitType traitType,
    required TokenTraitValue value,
  }) = _TokenMetadataAttribute;
}
