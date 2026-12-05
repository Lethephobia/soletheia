import 'package:freezed_annotation/freezed_annotation.dart';

import 'block_time_exception.dart';
import 'unix_timestamp.dart';

part 'block_time.freezed.dart';

/// The estimated time at which a block was produced, in UTC.
@Freezed(copyWith: false)
sealed class BlockTime with _$BlockTime {
  factory BlockTime(DateTime value) = _BlockTime;

  factory BlockTime.fromUnixSeconds(int seconds) {
    final dateTime = UnixTimestamp(seconds).toUtcDateTime();
    if (dateTime == null) throw BlockTimeOutOfRange(seconds);
    return BlockTime(dateTime);
  }

  BlockTime._(DateTime value) : value = value.toUtc();

  final DateTime value;
}
