import 'dart:async';

import 'package:application/application.dart';

import '../../rust_bridge/api/account/create_mnemonic_account_keys.dart'
    as rust;
import '../../rust_bridge/application/account/mnemonic_account_creation_mode.dart'
    as rust;
import '../../rust_bridge/application/account/mnemonic_account_key_creator_error.dart'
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
import '../../rust_bridge/application/vanity/vanity_search_control.dart'
    as rust;

final class RustMnemonicAccountKeyCreator implements MnemonicAccountKeyCreator {
  const RustMnemonicAccountKeyCreator();

  static const _progressInterval = Duration(milliseconds: 500);

  @override
  Future<MnemonicAccount> create({
    required MnemonicWordlist wordlist,
    required MnemonicAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
    Future<void>? vanitySearchCancellation,
    void Function(VanitySearchProgress?)? onVanitySearchProgress,
  }) async {
    final search = rust.VanitySearchControl();
    Timer? timer;
    if (mode is VanityMnemonicAccountCreationMode &&
        onVanitySearchProgress != null) {
      final watch = Stopwatch()..start();
      timer = Timer.periodic(_progressInterval, (tick) {
        final attempts = search.activeAttempts();
        if (attempts == null) {
          tick.cancel();
          onVanitySearchProgress(null);
        } else {
          onVanitySearchProgress(
            VanitySearchProgress(
              attempts: attempts.toInt(),
              elapsed: watch.elapsed,
            ),
          );
        }
      });
    }
    var active = true;
    unawaited(
      vanitySearchCancellation?.then((_) {
        if (active) {
          timer?.cancel();
          search.cancel();
        }
      }),
    );
    try {
      final account = await rust.createMnemonicAccountKeys(
        search: search,
        wordlist: _toRustWordlist(wordlist),
        mode: _toRustMode(mode),
        passphrase: rust.MnemonicPassphrase(value: passphrase.value),
        derivationPath: rust.DerivationPath.parse(value: derivationPath.value),
      );
      if (timer?.isActive ?? false) {
        timer?.cancel();
        onVanitySearchProgress?.call(null);
      }
      return MnemonicAccount(
        address: AccountAddress(account.address.value.inner),
        mnemonicId: MnemonicId(account.mnemonicId.value.inner),
      );
    } on rust.MnemonicAccountKeyCreatorError_VanitySearchCancelled {
      throw const VanitySearchCancelledException();
    } finally {
      active = false;
      timer?.cancel();
      search.dispose();
    }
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
