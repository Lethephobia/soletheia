import 'package:application/account.dart';

import '../../rust_bridge/api/account/is_account_address_on_curve.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustAccountAddressCurveChecker
    implements AccountAddressCurveChecker {
  const RustAccountAddressCurveChecker();

  @override
  bool isOnCurve(AccountAddress address) {
    return rust.isAccountAddressOnCurve(
      address: rust.AccountAddress(value: rust.U8Array32(address.bytes)),
    );
  }
}
