import 'package:application/wallet_account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../unit_of_work.dart';
import 'wallet_account_repository.dart';

part 'mnemonic_wallet_account_importer.g.dart';

@riverpod
MnemonicWalletAccountImporter mnemonicWalletAccountImporter(Ref ref) {
  return DefaultMnemonicWalletAccountImporter(
    const RustMnemonicWalletAccountKeyImporter(),
    ref.watch(walletAccountRepositoryProvider),
    ref.watch(unitOfWorkFactoryProvider),
  );
}
