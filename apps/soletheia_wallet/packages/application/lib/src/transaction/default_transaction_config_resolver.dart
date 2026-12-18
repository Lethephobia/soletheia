import 'compute_unit_limit.dart';
import 'compute_units.dart';
import 'loaded_accounts_data_size_limit.dart';
import 'transaction_byte_size.dart';
import 'transaction_config.dart';
import 'transaction_config_draft.dart';
import 'transaction_config_resolver.dart';
import 'transaction_config_resolver_config.dart';
import 'transaction_config_resolver_exception.dart';
import 'transaction_simulation.dart';

final class DefaultTransactionConfigResolver
    implements TransactionConfigResolver {
  DefaultTransactionConfigResolver({TransactionConfigResolverConfig? config})
    : config = config ?? TransactionConfigResolverConfig();

  final TransactionConfigResolverConfig config;

  @override
  TransactionConfig forSimulation(TransactionConfigDraft draft) {
    return TransactionConfig(
      computeUnitLimit: switch (draft.computeUnitLimit) {
        AutoComputeUnitLimit() => ComputeUnitLimit.maximum,
        FixedComputeUnitLimit(:final value) => value,
      },
      loadedAccountsDataSizeLimit: switch (draft.loadedAccountsDataSizeLimit) {
        AutoLoadedAccountsDataSizeLimit() =>
          LoadedAccountsDataSizeLimit.maximum,
        FixedLoadedAccountsDataSizeLimit(:final value) => value,
      },
      heapSize: draft.heapSize,
      priorityFee: draft.priorityFee,
    );
  }

  @override
  TransactionConfig resolve(
    TransactionConfigDraft draft, {
    required TransactionSimulation simulation,
  }) {
    if (simulation.err case final error?) {
      throw TransactionConfigSimulationFailed(error);
    }

    final ComputeUnits computeUnitLimit;
    switch (draft.computeUnitLimit) {
      case FixedComputeUnitLimit(:final value):
        computeUnitLimit = value;
      case AutoComputeUnitLimit():
        final units = simulation.unitsConsumed;
        if (units == null) throw const MissingUnitsConsumed();
        final limit = config.computeUnitLimitMargin.limitFor(
          units.value,
          maximum: ComputeUnitLimit.maximum.value,
        );
        computeUnitLimit = ComputeUnits(limit);
    }

    final TransactionByteSize loadedAccountsDataSizeLimit;
    switch (draft.loadedAccountsDataSizeLimit) {
      case FixedLoadedAccountsDataSizeLimit(:final value):
        loadedAccountsDataSizeLimit = value;
      case AutoLoadedAccountsDataSizeLimit():
        final size = simulation.loadedAccountsDataSize;
        if (size == null) throw const MissingLoadedAccountsDataSize();
        final limit = config.loadedAccountsDataSizeLimitMargin.limitFor(
          BigInt.from(size.value),
          maximum: BigInt.from(LoadedAccountsDataSizeLimit.maximum.value),
        );
        loadedAccountsDataSizeLimit = TransactionByteSize(limit.toInt());
    }

    return TransactionConfig(
      computeUnitLimit: computeUnitLimit,
      loadedAccountsDataSizeLimit: loadedAccountsDataSizeLimit,
      heapSize: draft.heapSize,
      priorityFee: draft.priorityFee,
    );
  }
}
