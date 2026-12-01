import 'package:application/account.dart';
import 'package:application/inscription.dart';

import '../json_rpc_client.dart';
import 'get_inscription_account.dart';

class JsonRpcInscriptionReader implements InscriptionReader {
  const JsonRpcInscriptionReader(this._client);

  final JsonRpcClient _client;

  @override
  Future<InscriptionData> read(AccountAddress address) async {
    try {
      final response = await _client.call(GetInscriptionAccount(address));
      return response.result ?? (throw const InscriptionAccountUnavailable());
    } on InscriptionReaderException {
      rethrow;
    } on Exception catch (error) {
      throw InscriptionReadFailed(error);
    }
  }
}
