part of '../router.dart';

class AccountDetailRoute extends RelativeGoRouteData with $AccountDetailRoute {
  const AccountDetailRoute({required this.addressPath});

  // A comma cannot occur in a Base58 address. Keep the chain in the URL so
  // linked accounts can be revisited without a recursive route declaration.
  final String addressPath;

  static void open(BuildContext context, AccountAddress address) {
    final state = GoRouterState.of(context);
    final key = address.toBase58();
    final linked =
        AccountTransactionsShell.addressOf(context) != null ||
        AccountTokensShell.addressOf(context) != null;
    final current =
        state.pathParameters[linked ? 'linkedAddressPath' : 'addressPath'];
    if (current == null ||
        Uri.parse(state.matchedLocation).pathSegments.lastOrNull != current) {
      if (linked) {
        _openChild(context, LinkedAccountDetailRoute(linkedAddressPath: key));
      } else {
        AccountDetailRoute(addressPath: key).goRelative(context);
      }
      return;
    }
    final chain = current.split(',');
    final index = chain.indexOf(key);
    final next = index < 0 ? [...chain, key] : chain.sublist(0, index + 1);
    _go(context, state.uri, next);
  }

  static void _openCollection(BuildContext context, RelativeGoRouteData route) {
    final state = GoRouterState.of(context);
    if (state.pathParameters.containsKey('linkedAddressPath') &&
        !_pushed(GoRouter.of(context))) {
      route.pushRelative<void>(context);
    } else {
      _openChild(context, route);
    }
  }

  // go_router resolves relative locations against the declarative URL.
  // After a push, only router.state.uri includes the topmost collection.
  static bool _pushed(GoRouter router) {
    return router.routerDelegate.currentConfiguration.uri != router.state.uri;
  }

  static void _openChild(BuildContext context, RelativeGoRouteData child) {
    final router = GoRouter.of(context);
    if (_pushed(router)) {
      router.push<void>('${router.state.uri.path}/${child.subLocation}');
    } else {
      child.goRelative(context);
    }
  }

  static void _selectDetail(GoRouter router, Uri base, String location) {
    if (!_pushed(router)) {
      router.go(location);
    } else if (router.state.uri.path == base.path) {
      router.push<void>(location);
    } else {
      router.replace<void>(location);
    }
  }

  static void _go(BuildContext context, Uri uri, List<String> chain) {
    final segments = [...uri.pathSegments]..last = chain.join(',');
    final router = GoRouter.of(context);
    final location = uri.replace(pathSegments: ['', ...segments]).toString();
    if (_pushed(router)) {
      router.replace<void>(location);
    } else {
      router.go(location);
    }
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final addresses = addressPath.split(',');
    void back() {
      _go(context, state.uri, addresses.sublist(0, addresses.length - 1));
    }

    return NavigatorPopHandler<void>(
      enabled: addresses.length > 1,
      onPopWithResult: (_) => back(),
      child: Navigator(
        pages: [
          for (var i = 0; i < addresses.length; i++)
            MaterialPage<void>(
              key: ValueKey((i, addresses[i])),
              child: AccountDetailView(
                address: addresses[i],
                leading: i == 0
                    ? BackButton(onPressed: () => GoRouter.of(context).pop())
                    : null,
              ),
            ),
        ],
        onDidRemovePage: (page) {
          if (addresses.length > 1 &&
              page.key == ValueKey((addresses.length - 1, addresses.last)) &&
              context.mounted &&
              GoRouter.of(context).state.uri == state.uri) {
            back();
          }
        },
      ),
    );
  }
}

const _accountDetailRoute = TypedRelativeGoRoute<AccountDetailRoute>(
  path: 'account/:addressPath',
  routes: [
    _accountTokensShellRoute,
    _accountTransactionsShellRoute,
    _programIdlReferenceShellRoute,
    _receiveRoute,
    _clusterSwitchRoute,
    _settingsShellRoute,
    _walletAccountListShellRoute,
  ],
);
