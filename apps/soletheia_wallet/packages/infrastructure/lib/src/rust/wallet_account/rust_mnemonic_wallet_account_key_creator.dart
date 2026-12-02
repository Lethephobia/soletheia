import 'dart:async';

import 'package:application/application.dart';

import '../../rust_bridge/api/wallet_account/create_mnemonic_wallet_account_keys.dart'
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
import '../../rust_bridge/application/wallet_account/mnemonic_wallet_account_creation_mode.dart'
    as rust;
import '../../rust_bridge/application/wallet_account/mnemonic_wallet_account_key_creator_error.dart'
    as rust;

final class RustMnemonicWalletAccountKeyCreator
    implements MnemonicWalletAccountKeyCreator {
  const RustMnemonicWalletAccountKeyCreator();

  static const _progressInterval = Duration(milliseconds: 500);

  @override
  Future<MnemonicWalletAccount> create({
    required MnemonicWordlist wordlist,
    required MnemonicWalletAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
    Future<void>? vanitySearchCancellation,
    void Function(VanitySearchProgress?)? onVanitySearchProgress,
  }) async {
    final search = rust.VanitySearchControl();
    Timer? timer;
    if (mode is VanityMnemonicWalletAccountCreationMode &&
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
      final walletAccount = await rust.createMnemonicWalletAccountKeys(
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
      return MnemonicWalletAccount(
        address: AccountAddress(walletAccount.address.value.inner),
        mnemonicId: MnemonicId(walletAccount.mnemonicId.value.inner),
      );
    } on rust.MnemonicWalletAccountKeyCreatorError_VanitySearchCancelled {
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

  static rust.MnemonicWalletAccountCreationMode _toRustMode(
    MnemonicWalletAccountCreationMode mode,
  ) {
    return switch (mode) {
      RandomMnemonicWalletAccountCreationMode(:final wordCount) =>
        rust.MnemonicWalletAccountCreationMode.random(
          _toRustWordCount(wordCount),
        ),
      EntropyMnemonicWalletAccountCreationMode(:final entropy) =>
        rust.MnemonicWalletAccountCreationMode.entropy(
          rust.MnemonicEntropy(bytes: entropy.bytes),
        ),
      VanityMnemonicWalletAccountCreationMode(
        :final wordCount,
        :final pattern,
      ) =>
        rust.MnemonicWalletAccountCreationMode.vanity(
          wordCount: _toRustWordCount(wordCount),
          pattern: rust.VanityAddressPattern(
            prefix: pattern.prefix,
            suffix: pattern.suffix,
          ),
        ),
    };
  }
}
