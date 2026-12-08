import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import 'get_transaction.dart';

class JsonRpcTransactionReader implements TransactionReader {
  const JsonRpcTransactionReader({required this.client});

  static const _unsupportedVersion = -32015;

  final JsonRpcClient client;

  @override
  Future<Transaction?> fetchBySignature(TransactionSignature signature) async {
    try {
      final response = await client.call(GetTransaction(signature));
      return response.result;
    } on TransactionReaderException {
      rethrow;
    } on JsonRpcServerError catch (error) {
      if (error.code == _unsupportedVersion) {
        throw const UnsupportedTransactionVersion();
      }
      throw TransactionReadFailed(error);
    } on Exception catch (error) {
      throw TransactionReadFailed(error);
    }
  }
}
