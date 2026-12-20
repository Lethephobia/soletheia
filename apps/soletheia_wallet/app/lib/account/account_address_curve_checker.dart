import 'package:application/account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'account_address_curve_checker.g.dart';

@riverpod
AccountAddressCurveChecker accountAddressCurveChecker(Ref ref) {
  return const RustAccountAddressCurveChecker();
}
