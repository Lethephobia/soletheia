import 'transaction_execution_error.dart';

sealed class TransactionConfigResolverException implements Exception {
  const TransactionConfigResolverException();
}

final class TransactionConfigSimulationFailed
    extends TransactionConfigResolverException {
  const TransactionConfigSimulationFailed(this.error);

  final TransactionExecutionError error;
}

final class MissingUnitsConsumed extends TransactionConfigResolverException {
  const MissingUnitsConsumed();
}

final class MissingLoadedAccountsDataSize
    extends TransactionConfigResolverException {
  const MissingLoadedAccountsDataSize();
}
