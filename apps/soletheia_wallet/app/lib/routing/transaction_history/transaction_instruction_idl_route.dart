part of '../router.dart';

class TransactionInstructionIdlRoute extends RelativeGoRouteData
    with $TransactionInstructionIdlRoute {
  const TransactionInstructionIdlRoute({
    required this.programId,
    required this.entry,
    this.account,
    this.types = const [],
  });

  final String programId;
  final String entry;
  final String? account;
  final List<String> types;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgramIdlEntryRoute(
      category: ProgramIdlCategory.instructions,
      entry: entry,
      account: account,
      types: types,
    )._buildDetail(context, state, programId);
  }
}

const _transactionInstructionIdlRoute =
    TypedRelativeGoRoute<TransactionInstructionIdlRoute>(
      path: 'program/:programId/idl/instructions/:entry',
      routes: [
        _programIdlJsonRoute,
        _clusterSwitchRoute,
        _settingsShellRoute,
        _walletAccountListShellRoute,
      ],
    );
