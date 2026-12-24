import 'package:application/vanity.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../vanity.dart';

part 'vanity_search_estimate_view_model.g.dart';

@riverpod
VanitySearchEstimate vanitySearchEstimateViewModel(
  Ref ref,
  VanityAddressPattern pattern,
) {
  final rate = ref.watch(vanitySearchRateProvider).asData?.value;
  return ref
      .watch(vanitySearchEstimatorProvider)
      .estimate(
        pattern,
        attemptsPerSecond: rate,
      );
}
