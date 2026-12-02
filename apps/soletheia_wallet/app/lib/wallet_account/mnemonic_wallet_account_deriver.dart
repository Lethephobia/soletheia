import 'package:application/wallet_account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../unit_of_work.dart';
import 'wallet_account_repository.dart';

part 'mnemonic_wallet_account_deriver.g.dart';

@riverpod
MnemonicWalletAccountDeriver mnemonicWalletAccountDeriver(Ref ref) {
  return DefaultMnemonicWalletAccountDeriver(
    const RustMnemonicWalletAccountKeyDeriver(),
    ref.watch(walletAccountRepositoryProvider),
    ref.watch(unitOfWorkFactoryProvider),
  );
}
