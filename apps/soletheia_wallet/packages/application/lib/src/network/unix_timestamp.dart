import 'package:freezed_annotation/freezed_annotation.dart';

part 'unix_timestamp.freezed.dart';

/// Seconds since the Unix epoch, as stored in Solana's signed 64-bit clock.
@Freezed(copyWith: false)
sealed class UnixTimestamp with _$UnixTimestamp {
  const factory UnixTimestamp(int value) = _UnixTimestamp;
}
