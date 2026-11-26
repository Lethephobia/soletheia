import 'package:freezed_annotation/freezed_annotation.dart';

part 'vanity_search_progress.freezed.dart';

@freezed
sealed class VanitySearchProgress with _$VanitySearchProgress {
  const factory VanitySearchProgress({
    required int attempts,
    required Duration elapsed,
  }) = _VanitySearchProgress;
}
