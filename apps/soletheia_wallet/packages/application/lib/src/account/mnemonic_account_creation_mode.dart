import 'package:freezed_annotation/freezed_annotation.dart';

import '../mnemonic/mnemonic_entropy.dart';
import '../mnemonic/mnemonic_word_count.dart';
import '../vanity/vanity_address_pattern.dart';

part 'mnemonic_account_creation_mode.freezed.dart';

@Freezed(copyWith: false, toStringOverride: false)
sealed class MnemonicAccountCreationMode with _$MnemonicAccountCreationMode {
  /// Use cryptographically secure randomness for a phrase of [wordCount] words.
  const factory MnemonicAccountCreationMode.random(
    MnemonicWordCount wordCount,
  ) = RandomMnemonicAccountCreationMode;

  /// Derive the phrase deterministically; the entropy length sets the word count.
  const factory MnemonicAccountCreationMode.entropy(MnemonicEntropy entropy) =
      EntropyMnemonicAccountCreationMode;

  /// Generate candidates until the derived address matches [pattern].
  const factory MnemonicAccountCreationMode.vanity({
    required MnemonicWordCount wordCount,
    required VanityAddressPattern pattern,
  }) = VanityMnemonicAccountCreationMode;
}
