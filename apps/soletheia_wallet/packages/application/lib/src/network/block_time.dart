import 'package:freezed_annotation/freezed_annotation.dart';

import 'block_time_exception.dart';

part 'block_time.freezed.dart';

/// The estimated time at which a block was produced, in UTC.
@Freezed(copyWith: false)
sealed class BlockTime with _$BlockTime {
  factory BlockTime(DateTime value) = _BlockTime;

  factory BlockTime.fromUnixSeconds(int seconds) {
    if (seconds < -_maxUnixSeconds || seconds > _maxUnixSeconds) {
      throw BlockTimeOutOfRange(seconds);
    }
    return BlockTime(
      DateTime.fromMillisecondsSinceEpoch(
        seconds * Duration.millisecondsPerSecond,
        isUtc: true,
      ),
    );
  }

  BlockTime._(DateTime value) : value = value.toUtc();

  // DateTime can represent 100 million days on either side of the Unix epoch.
  static const _maxUnixSeconds = 100000000 * Duration.secondsPerDay;

  final DateTime value;
}
