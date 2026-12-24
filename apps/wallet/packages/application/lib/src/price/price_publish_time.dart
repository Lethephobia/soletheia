import 'package:freezed_annotation/freezed_annotation.dart';

part 'price_publish_time.freezed.dart';

/// The UTC instant when an oracle published a price.
@Freezed(copyWith: false)
sealed class PricePublishTime with _$PricePublishTime {
  factory PricePublishTime(DateTime value) = _PricePublishTime;

  PricePublishTime._(DateTime value) : value = value.toUtc();

  final DateTime value;

  // DateTime supports up to 100 million days from the Unix epoch.
  static const _maxUnixSeconds = 100000000 * Duration.secondsPerDay;

  /// Returns null for nonpositive or unrepresentable oracle timestamps.
  static PricePublishTime? tryFromUnixSeconds(int seconds) {
    if (seconds <= 0 || seconds > _maxUnixSeconds) return null;
    return PricePublishTime(
      DateTime.fromMillisecondsSinceEpoch(
        seconds * Duration.millisecondsPerSecond,
        isUtc: true,
      ),
    );
  }

  bool isAfter(PricePublishTime other) => value.isAfter(other.value);
}
