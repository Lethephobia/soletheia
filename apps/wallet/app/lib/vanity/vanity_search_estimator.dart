import 'package:application/vanity.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'vanity_search_estimator.g.dart';

@riverpod
VanitySearchEstimator vanitySearchEstimator(Ref ref) {
  return const DefaultVanitySearchEstimator();
}
