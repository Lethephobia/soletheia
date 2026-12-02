import 'package:application/wallet_account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../unit_of_work.dart';
import 'wallet_account_repository.dart';

part 'wallet_account_deleter.g.dart';

@riverpod
WalletAccountDeleter walletAccountDeleter(Ref ref) {
  return DefaultWalletAccountDeleter(
    const RustWalletAccountKeyDeleter(),
    ref.watch(walletAccountRepositoryProvider),
    ref.watch(unitOfWorkFactoryProvider),
  );
}
