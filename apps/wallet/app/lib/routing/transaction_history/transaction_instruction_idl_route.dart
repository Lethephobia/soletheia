part of '../router.dart';

class TransactionInstructionIdlRoute extends RelativeGoRouteData
    with $TransactionInstructionIdlRoute {
  const TransactionInstructionIdlRoute({
    required this.programId,
    required this.entry,
    this.parents = const [],
    this.account,
    this.types = const [],
  });

  factory TransactionInstructionIdlRoute.fromId({
    required String programId,
    required ProgramIdlEntryId id,
  }) {
    final path = id.instructionPath;
    return TransactionInstructionIdlRoute(
      programId: programId,
      entry: path.last,
      parents: path.sublist(0, path.length - 1),
    );
  }

  final String programId;
  final String entry;
  final List<String> parents;
  final String? account;
  final List<String> types;

  void open(BuildContext context) {
    AccountDetailRoute._openChild(context, this);
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgramIdlEntryRoute(
      category: ProgramIdlCategory.instructions,
      entry: entry,
      parents: parents,
      account: account,
      types: types,
    )._buildDetail(context, state, programId);
  }
}

const _transactionInstructionIdlRoute =
    TypedRelativeGoRoute<TransactionInstructionIdlRoute>(
      path: 'program/:programId/idl/instructions/:entry',
      routes: [
        _clusterSwitchRoute,
        _settingsShellRoute,
        _walletAccountListShellRoute,
      ],
    );
