import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_extension_type.dart';
import 'mint_extension_type_id.dart';
import 'mint_extension_value.dart';

part 'mint_extension.freezed.dart';

@freezed
sealed class MintExtension with _$MintExtension {
  /// A recognized extension. A null [value] means its payload could not be decoded.
  const factory MintExtension.known(
    MintExtensionType type, {
    MintExtensionValue? value,
  }) = KnownMintExtension;

  const factory MintExtension.unknown(MintExtensionTypeId typeId) =
      UnknownMintExtension;
}
