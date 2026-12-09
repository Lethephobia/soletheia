import 'package:application/account.dart';
import 'package:application/inscription.dart';

import '../json_rpc_client.dart';

class JsonRpcInscriptionReader implements InscriptionReader {
  const JsonRpcInscriptionReader(this._client);

  static final _program = AccountAddress.fromBase58(
    '1NSCRfGeyo7wPUazGbaPBUsTM49e1k2aXewHGARfzSo',
  );

  final JsonRpcClient _client;

  @override
  Future<InscriptionData> read(AccountAddress address) async {
    try {
      final key = address.toBase58();
      final snapshot = await _client.accounts.read(
        {key},
        commitment: 'confirmed',
        minContextSlot: 0,
      );
      final account = snapshot.accounts[key];
      if (account == null || account.owner != _program) {
        throw const InscriptionAccountUnavailable();
      }
      return InscriptionData(account.bytes);
    } on InscriptionReaderException {
      rethrow;
    } on Exception catch (error) {
      throw InscriptionReadFailed(error);
    }
  }
}
