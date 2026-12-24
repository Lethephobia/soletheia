import '../account/account_address.dart';

abstract final class ComputeBudgetProgram {
  static final programId = AccountAddress.fromBase58(
    'ComputeBudget111111111111111111111111111111',
  );

  static const requestHeapFrame = 1;
}
