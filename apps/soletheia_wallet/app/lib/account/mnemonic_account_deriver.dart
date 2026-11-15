import 'package:application/account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../unit_of_work.dart';
import 'account_repository.dart';

part 'mnemonic_account_deriver.g.dart';

@riverpod
MnemonicAccountDeriver mnemonicAccountDeriver(Ref ref) {
  return DefaultMnemonicAccountDeriver(
    const RustMnemonicAccountKeyDeriver(),
    ref.watch(accountRepositoryProvider),
    ref.watch(unitOfWorkFactoryProvider),
  );
}
