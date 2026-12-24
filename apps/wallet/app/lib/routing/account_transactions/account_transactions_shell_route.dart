part of '../router.dart';

class AccountTransactionsShellRoute extends ShellRouteData {
  const AccountTransactionsShellRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final address = state.pathParameters['addressPath']!.split(',').last;
    return AccountTransactionsShell(
      address: AccountAddress.fromBase58(address),
      selectedSignature: state.pathParameters['accountSignature'],
      navigator: navigator,
    );
  }
}

const _accountTransactionsShellRoute =
    TypedShellRoute<AccountTransactionsShellRoute>(
      routes: [
        TypedRelativeGoRoute<AccountTransactionsRoute>(
          path: 'transactions',
          routes: [
            TypedRelativeGoRoute<AccountTransactionDetailRoute>(
              path: ':accountSignature',
              routes: [
                _transactionLogsRoute,
                TypedRelativeGoRoute<AccountTransactionInstructionRoute>(
                  path: 'instruction/:accountPosition',
                  routes: [
                    _transactionLogsRoute,
                    _transactionInstructionIdlRoute,
                    _linkedAccountDetailRoute,
                    _clusterSwitchRoute,
                    _settingsShellRoute,
                    _walletAccountListShellRoute,
                  ],
                ),
                _linkedAccountDetailRoute,
                _clusterSwitchRoute,
                _settingsShellRoute,
                _walletAccountListShellRoute,
              ],
            ),
          ],
        ),
      ],
    );
