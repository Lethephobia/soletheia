import 'package:freezed_annotation/freezed_annotation.dart';

part 'private_key.freezed.dart';

/// A Solana keypair exported in Base58 format.
@Freezed(copyWith: false, toStringOverride: false)
sealed class PrivateKey with _$PrivateKey {
  const factory PrivateKey(String base58) = _PrivateKey;

  const PrivateKey._();

  @override
  String toString() => 'PrivateKey(<redacted>)';
}
