import 'package:application/application.dart';

import '../../rust_bridge/api/account/create_mnemonic_account_keys.dart'
    as rust;
import '../../rust_bridge/application/account/mnemonic_account_creation_mode.dart'
    as rust;
import '../../rust_bridge/application/keypair/derivation_path.dart' as rust;
import '../../rust_bridge/application/mnemonic/mnemonic_entropy.dart' as rust;
import '../../rust_bridge/application/mnemonic/mnemonic_passphrase.dart'
    as rust;
import '../../rust_bridge/application/mnemonic/mnemonic_word_count.dart'
    as rust;
import '../../rust_bridge/application/mnemonic/mnemonic_wordlist.dart' as rust;
import '../../rust_bridge/application/vanity/vanity_address_pattern.dart'
    as rust;

final class RustMnemonicAccountKeyCreator implements MnemonicAccountKeyCreator {
  const RustMnemonicAccountKeyCreator();

  @override
  Future<MnemonicAccount> create({
    required MnemonicWordlist wordlist,
    required MnemonicAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    final account = await rust.createMnemonicAccountKeys(
      wordlist: _toRustWordlist(wordlist),
      mode: _toRustMode(mode),
      passphrase: rust.MnemonicPassphrase(value: passphrase.value),
      derivationPath: rust.DerivationPath.parse(value: derivationPath.value),
    );
    return MnemonicAccount(
      address: AccountAddress(account.address.value.inner),
      mnemonicId: MnemonicId(account.mnemonicId.value.inner),
    );
  }

  static rust.MnemonicWordlist _toRustWordlist(MnemonicWordlist wordlist) {
    return switch (wordlist) {
      MnemonicWordlist.english => rust.MnemonicWordlist.english,
      MnemonicWordlist.japanese => rust.MnemonicWordlist.japanese,
      MnemonicWordlist.korean => rust.MnemonicWordlist.korean,
      MnemonicWordlist.simplifiedChinese =>
        rust.MnemonicWordlist.simplifiedChinese,
      MnemonicWordlist.traditionalChinese =>
        rust.MnemonicWordlist.traditionalChinese,
      MnemonicWordlist.french => rust.MnemonicWordlist.french,
      MnemonicWordlist.italian => rust.MnemonicWordlist.italian,
      MnemonicWordlist.spanish => rust.MnemonicWordlist.spanish,
      MnemonicWordlist.czech => rust.MnemonicWordlist.czech,
      MnemonicWordlist.portuguese => rust.MnemonicWordlist.portuguese,
    };
  }

  static rust.MnemonicWordCount _toRustWordCount(MnemonicWordCount wordCount) {
    return switch (wordCount) {
      MnemonicWordCount.words12 => rust.MnemonicWordCount.words12,
      MnemonicWordCount.words15 => rust.MnemonicWordCount.words15,
      MnemonicWordCount.words18 => rust.MnemonicWordCount.words18,
      MnemonicWordCount.words21 => rust.MnemonicWordCount.words21,
      MnemonicWordCount.words24 => rust.MnemonicWordCount.words24,
    };
  }

  static rust.MnemonicAccountCreationMode _toRustMode(
    MnemonicAccountCreationMode mode,
  ) {
    return switch (mode) {
      RandomMnemonicAccountCreationMode(:final wordCount) =>
        rust.MnemonicAccountCreationMode.random(_toRustWordCount(wordCount)),
      EntropyMnemonicAccountCreationMode(:final entropy) =>
        rust.MnemonicAccountCreationMode.entropy(
          rust.MnemonicEntropy(bytes: entropy.bytes),
        ),
      VanityMnemonicAccountCreationMode(:final wordCount, :final pattern) =>
        rust.MnemonicAccountCreationMode.vanity(
          wordCount: _toRustWordCount(wordCount),
          pattern: rust.VanityAddressPattern(
            prefix: pattern.prefix,
            suffix: pattern.suffix,
          ),
        ),
    };
  }
}
