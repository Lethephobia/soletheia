import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_properties.freezed.dart';

/// JSON properties with a plugin- or provider-defined schema.
@Freezed(copyWith: false)
final class NftProperties with _$NftProperties {
  NftProperties(Map<String, Object?> fields) : value = _freezeMap(fields);

  final Map<String, Object?> value;

  static Map<String, Object?> _freezeMap(Map<String, Object?> fields) {
    return Map.unmodifiable(
      fields.map((key, value) => MapEntry(key, _freeze(value))),
    );
  }

  static Object? _freeze(Object? value) {
    return switch (value) {
      Map<String, Object?> fields => _freezeMap(fields),
      List<Object?> items => List<Object?>.unmodifiable(items.map(_freeze)),
      _ => value,
    };
  }
}
