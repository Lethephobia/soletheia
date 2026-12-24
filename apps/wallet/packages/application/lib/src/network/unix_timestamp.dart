import 'package:freezed_annotation/freezed_annotation.dart';

part 'unix_timestamp.freezed.dart';

/// Seconds since the Unix epoch, as stored in Solana's signed 64-bit clock.
@Freezed(copyWith: false)
sealed class UnixTimestamp with _$UnixTimestamp {
  const UnixTimestamp._();

  const factory UnixTimestamp(int value) = _UnixTimestamp;

  // Dart DateTime supports up to 100 million days on either side of the epoch.
  static const _maxDateTimeSeconds = 100000000 * Duration.secondsPerDay;

  DateTime? toUtcDateTime() {
    if (value < -_maxDateTimeSeconds || value > _maxDateTimeSeconds) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(
      value * Duration.millisecondsPerSecond,
      isUtc: true,
    );
  }
}
