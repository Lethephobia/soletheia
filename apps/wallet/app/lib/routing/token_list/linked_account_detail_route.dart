part of '../router.dart';

class LinkedAccountDetailRoute extends RelativeGoRouteData
    with $LinkedAccountDetailRoute {
  const LinkedAccountDetailRoute({required this.linkedAddressPath});

  final String linkedAddressPath;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AccountDetailRoute(addressPath: linkedAddressPath)
        .build(context, state);
  }
}

const _linkedAccountDetailRoute =
    TypedRelativeGoRoute<LinkedAccountDetailRoute>(
      path: 'account/:linkedAddressPath',
      routes: [
        _programIdlReferenceShellRoute,
        _receiveRoute,
        _clusterSwitchRoute,
        _settingsShellRoute,
        _walletAccountListShellRoute,
      ],
    );
