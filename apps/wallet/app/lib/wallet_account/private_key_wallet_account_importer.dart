import 'package:application/wallet_account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../unit_of_work.dart';
import 'wallet_account_repository.dart';

part 'private_key_wallet_account_importer.g.dart';

@riverpod
PrivateKeyWalletAccountImporter privateKeyWalletAccountImporter(Ref ref) {
  return DefaultPrivateKeyWalletAccountImporter(
    const RustPrivateKeyWalletAccountKeyImporter(),
    ref.watch(walletAccountRepositoryProvider),
    ref.watch(unitOfWorkFactoryProvider),
  );
}
