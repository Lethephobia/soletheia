import 'package:freezed_annotation/freezed_annotation.dart';

part 'mnemonic.freezed.dart';

/// Ordered BIP-39 words exported from secure storage.
@Freezed(copyWith: false, toStringOverride: false)
sealed class Mnemonic with _$Mnemonic {
  factory Mnemonic(List<String> words) = _Mnemonic;

  Mnemonic._(List<String> words) : words = List.unmodifiable(words);

  final List<String> words;

  @override
  String toString() => 'Mnemonic(<redacted>)';
}
