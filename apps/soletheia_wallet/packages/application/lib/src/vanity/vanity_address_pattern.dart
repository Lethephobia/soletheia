import 'package:freezed_annotation/freezed_annotation.dart';

import 'vanity_address_pattern_exception.dart';

part 'vanity_address_pattern.freezed.dart';

/// Case-sensitive constraints on a Base58-encoded Solana address.
///
/// An empty part matches any prefix or suffix.
@Freezed(copyWith: false)
sealed class VanityAddressPattern with _$VanityAddressPattern {
  factory VanityAddressPattern({
    @Default('') String prefix,
    @Default('') String suffix,
  }) = _VanityAddressPattern;

  VanityAddressPattern._({required this.prefix, required this.suffix}) {
    if (prefix.isEmpty && suffix.isEmpty) {
      throw const EmptyVanityAddressPattern();
    }
    for (final part in [prefix, suffix]) {
      if (part.length > maxLength) throw VanityAddressPartTooLong(part);
      if (part.split('').any((character) => !alphabet.contains(character))) {
        throw InvalidVanityAddressCharacters(part);
      }
    }
  }

  static const alphabet =
      '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
  static const maxLength = 44;

  final String prefix;
  final String suffix;
}
