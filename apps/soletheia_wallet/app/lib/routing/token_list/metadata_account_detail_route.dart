part of '../router.dart';

class MetadataAccountDetailRoute extends GoRouteData
    with $MetadataAccountDetailRoute {
  const MetadataAccountDetailRoute({
    required this.mint,
    required this.metadataAddress,
  });

  final String mint;
  final String metadataAddress;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return MetadataAccountDetailView(
      mint: mint,
      metadataAddress: metadataAddress,
    );
  }
}
