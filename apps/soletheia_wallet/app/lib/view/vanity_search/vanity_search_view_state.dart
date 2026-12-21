import 'package:application/vanity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'vanity_search_view_state.freezed.dart';

@freezed
sealed class VanitySearchViewState with _$VanitySearchViewState {
  const VanitySearchViewState._();

  const factory VanitySearchViewState.idle() = VanitySearchIdle;

  const factory VanitySearchViewState.running({
    required VanityAddressPattern pattern,
    required VanitySearchProgress progress,
    @Default(false) bool inBackground,
    @Default(true) bool canCancel,
  }) = VanitySearchRunning;

  const factory VanitySearchViewState.backgroundSucceeded() =
      VanitySearchBackgroundSucceeded;

  const factory VanitySearchViewState.backgroundFailed() =
      VanitySearchBackgroundFailed;

  VanitySearchRunning? get backgroundSearch {
    return switch (this) {
      final VanitySearchRunning search when search.inBackground => search,
      _ => null,
    };
  }
}
