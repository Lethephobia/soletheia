import '../account/account_address.dart';
import 'inscription_data.dart';

abstract interface class InscriptionReader {
  /// Reads the inscription bytes from the configured cluster.
  Future<InscriptionData> read(AccountAddress address);
}
