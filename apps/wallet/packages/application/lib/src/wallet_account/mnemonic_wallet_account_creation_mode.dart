import 'package:freezed_annotation/freezed_annotation.dart';

import '../mnemonic/mnemonic_entropy.dart';
import '../mnemonic/mnemonic_word_count.dart';
import '../vanity/vanity_address_pattern.dart';

part 'mnemonic_wallet_account_creation_mode.freezed.dart';

@Freezed(copyWith: false, toStringOverride: false)
sealed class MnemonicWalletAccountCreationMode
    with _$MnemonicWalletAccountCreationMode {
  /// Use cryptographically secure randomness for a phrase of [wordCount] words.
  const factory MnemonicWalletAccountCreationMode.random(
    MnemonicWordCount wordCount,
  ) = RandomMnemonicWalletAccountCreationMode;

  /// Derive the phrase deterministically; the entropy length sets the word count.
  const factory MnemonicWalletAccountCreationMode.entropy(
    MnemonicEntropy entropy,
  ) = EntropyMnemonicWalletAccountCreationMode;

  /// Generate candidates until the derived address matches [pattern].
  const factory MnemonicWalletAccountCreationMode.vanity({
    required MnemonicWordCount wordCount,
    required VanityAddressPattern pattern,
  }) = VanityMnemonicWalletAccountCreationMode;
}
