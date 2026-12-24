part of '../router.dart';

class TransactionHistoryShellRoute extends ShellRouteData {
  const TransactionHistoryShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    return PaneBreakpoint.measure(
      child: ListDetailLayout(
        title: AppLocalizations.of(context).transactionHistoryTitle,
        actions: const [WalletAccountMenuButton()],
        list: TransactionHistoryView(
          selectedSignature: state.pathParameters['signature'],
        ),
        navigator: navigator,
      ),
    );
  }
}

const _transactionHistoryShellRoute =
    TypedShellRoute<TransactionHistoryShellRoute>(
      routes: [
        TypedGoRoute<TransactionHistoryRoute>(
          path: '/transactions',
          routes: [
            _clusterSwitchRoute,
            _settingsShellRoute,
            _walletAccountListShellRoute,
            TypedGoRoute<TransactionCreationRoute>(
              path: 'create',
              routes: [
                TypedGoRoute<TransactionReviewRoute>(path: 'review'),
                TypedGoRoute<TransactionConfigEditRoute>(
                  path: 'message-config/:field',
                ),
                TypedGoRoute<TransferSolInstructionEditRoute>(
                  path: 'transfer-sol',
                ),
                TypedGoRoute<TransferCheckedInstructionEditRoute>(
                  path: 'transfer-checked',
                ),
                TypedGoRoute<BurnCheckedInstructionEditRoute>(
                  path: 'burn-checked',
                ),
                TypedGoRoute<CloseAccountInstructionEditRoute>(
                  path: 'close-account',
                ),
                TypedGoRoute<CreateIdempotentInstructionEditRoute>(
                  path: 'create-idempotent',
                ),
                TypedGoRoute<MplCoreTransferV1InstructionEditRoute>(
                  path: 'mpl-core-transfer-v1',
                ),
                TypedGoRoute<MemoInstructionEditRoute>(path: 'memo'),
              ],
            ),
            TypedGoRoute<TransactionDetailRoute>(
              path: ':signature',
              routes: [
                _transactionLogsRoute,
                TypedGoRoute<TransactionInstructionDetailRoute>(
                  path: 'instruction/:position',
                  routes: [
                    _transactionLogsRoute,
                    _transactionInstructionIdlRoute,
                    _accountDetailRoute,
                    _clusterSwitchRoute,
                    _settingsShellRoute,
                    _walletAccountListShellRoute,
                  ],
                ),
                _accountDetailRoute,
                _clusterSwitchRoute,
                _settingsShellRoute,
                _walletAccountListShellRoute,
              ],
            ),
          ],
        ),
      ],
    );
