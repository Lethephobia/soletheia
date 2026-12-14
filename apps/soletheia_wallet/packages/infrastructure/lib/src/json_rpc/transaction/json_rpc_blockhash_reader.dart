import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import 'get_latest_blockhash.dart';

class JsonRpcBlockhashReader implements BlockhashReader {
  const JsonRpcBlockhashReader({required this.client});

  final JsonRpcClient client;

  @override
  Future<LatestBlockhash> fetchLatest() async {
    try {
      final response = await client.call(const GetLatestBlockhash());
      return response.result;
    } on Exception catch (error) {
      throw BlockhashReadFailed(error);
    }
  }
}
