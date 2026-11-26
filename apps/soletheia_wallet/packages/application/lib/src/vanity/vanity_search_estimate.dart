import 'package:freezed_annotation/freezed_annotation.dart';

part 'vanity_search_estimate.freezed.dart';

/// Estimates for independent trials at a constant search rate.
///
/// Seconds are doubles so estimates can exceed the range of a Duration.
/// Times are null without a measured rate. For an impossible pattern, the
/// expected attempts and estimated times at a positive rate are infinite.
@freezed
sealed class VanitySearchEstimate with _$VanitySearchEstimate {
  const factory VanitySearchEstimate({
    required double matchProbability,
    required double expectedAttempts,
    required double? medianSeconds,
    required double? percentile95Seconds,
  }) = _VanitySearchEstimate;
}
