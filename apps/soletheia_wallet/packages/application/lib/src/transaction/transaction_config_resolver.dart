import 'transaction_config.dart';
import 'transaction_config_draft.dart';
import 'transaction_simulation.dart';

abstract interface class TransactionConfigResolver {
  /// Reserves the full budget for automatic limits during initial simulation.
  TransactionConfig forSimulation(TransactionConfigDraft draft);

  /// Resolves only automatic limits from a successful [simulation].
  TransactionConfig resolve(
    TransactionConfigDraft draft, {
    required TransactionSimulation simulation,
  });
}
