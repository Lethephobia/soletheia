import 'account_address.dart';

abstract interface class AccountAddressCurveChecker {
  /// Checks the Ed25519 curve only. This does not establish ownership.
  bool isOnCurve(AccountAddress address);
}
