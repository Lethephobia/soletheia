import '../network/slot.dart';
import 'signable_transaction.dart';
import 'transaction_simulation.dart';

abstract interface class TransactionSimulator {
  /// Simulates an unsigned or partially signed transaction without replacing its blockhash.
  ///
  /// Pass the context slot from the blockhash lookup as [minContextSlot].
  /// Execution errors are returned in [TransactionSimulation.err].
  Future<TransactionSimulation> simulate(
    SignableTransaction transaction, {
    required Slot minContextSlot,
  });
}
