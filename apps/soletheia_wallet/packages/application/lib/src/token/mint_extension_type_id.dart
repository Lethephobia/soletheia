import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_extension_type_id_exception.dart';

part 'mint_extension_type_id.freezed.dart';

/// A Token-2022 extension's unsigned 16-bit discriminant.
@Freezed(copyWith: false)
sealed class MintExtensionTypeId with _$MintExtensionTypeId {
  factory MintExtensionTypeId(int value) = _MintExtensionTypeId;

  MintExtensionTypeId._(this.value) {
    if (value < 0 || value > 0xffff) {
      throw MintExtensionTypeIdOutOfRange(value);
    }
  }

  final int value;
}
