part of '../router.dart';

class SampleNftDetailRoute extends GoRouteData with $SampleNftDetailRoute {
  const SampleNftDetailRoute({required this.sample});

  final SampleNft sample;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SampleNftDetailView(sample: sample);
  }
}
