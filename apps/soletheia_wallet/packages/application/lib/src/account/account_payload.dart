import '../token/lamports.dart';
import 'account_address.dart';
import 'account_data.dart';

/// Fields shared by the decoded forms of an on-chain account.
abstract class AccountPayload {
  const AccountPayload();

  AccountAddress get accountAddress;
  AccountAddress get ownerProgram;
  Lamports get lamports;
  AccountData get data;
  bool get executable => false;
}
