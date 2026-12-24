import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import 'simulate_transaction.dart';

class JsonRpcTransactionSimulator implements TransactionSimulator {
  const JsonRpcTransactionSimulator({required this.client});

  final JsonRpcClient client;

  @override
  Future<TransactionSimulation> simulate(
    SignableTransaction transaction, {
    required Slot minContextSlot,
  }) async {
    try {
      final response = await client.call(
        SimulateTransaction(transaction, minContextSlot: minContextSlot),
      );
      return response.result;
    } on Exception catch (error) {
      throw TransactionSimulationFailed(error);
    }
  }
}
