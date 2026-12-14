import '../network/slot.dart';
import 'transaction_simulation.dart';
import 'unsigned_transaction.dart';

abstract interface class TransactionSimulator {
  /// Simulates the unsigned transaction using its original blockhash.
  ///
  /// Pass the context slot from the blockhash lookup as [minContextSlot].
  /// Execution errors are returned in [TransactionSimulation.err].
  Future<TransactionSimulation> simulate(
    UnsignedTransaction transaction, {
    required Slot minContextSlot,
  });
}
