import 'package:application/wallet_account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../unit_of_work.dart';
import 'wallet_account_repository.dart';

part 'mnemonic_wallet_account_creator.g.dart';

@riverpod
MnemonicWalletAccountCreator mnemonicWalletAccountCreator(Ref ref) {
  return DefaultMnemonicWalletAccountCreator(
    const RustMnemonicWalletAccountKeyCreator(),
    ref.watch(walletAccountRepositoryProvider),
    ref.watch(unitOfWorkFactoryProvider),
  );
}
