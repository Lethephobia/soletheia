import 'package:application/application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'entropy_validation_error.dart';
import 'mnemonic_creation_method.dart';
import 'mnemonic_wallet_account_creation_status.dart';

part 'mnemonic_wallet_account_creation_view_state.freezed.dart';

@Freezed(toStringOverride: false)
abstract class MnemonicWalletAccountCreationViewState
    with _$MnemonicWalletAccountCreationViewState {
  const MnemonicWalletAccountCreationViewState._();

  const factory MnemonicWalletAccountCreationViewState({
    @Default(MnemonicWordlist.english) MnemonicWordlist wordlist,
    @Default(MnemonicWordCount.words12) MnemonicWordCount wordCount,
    @Default(MnemonicCreationMethod.random) MnemonicCreationMethod method,
    @Default(false) bool hasBackgroundSearch,
    @Default('') String prefix,
    @Default('') String suffix,
    VanitySearchEstimate? vanityEstimate,
    VanityAddressPatternException? patternError,
    @Default('') String entropy,
    EntropyValidationError? entropyError,
    @Default('') String passphrase,
    @Default(MnemonicWalletAccountCreationViewState.defaultPath) String path,
    DerivationPathException? pathError,
    @Default(MnemonicWalletAccountCreationStatus.idle())
    MnemonicWalletAccountCreationStatus status,
  }) = _MnemonicWalletAccountCreationViewState;

  static const defaultPath = "m/44'/501'/0'/0'";

  int get hexLength => wordCount.entropyBytes * 2;

  bool get hasChanges {
    const initial = MnemonicWalletAccountCreationViewState();
    return wordlist != initial.wordlist ||
        wordCount != initial.wordCount ||
        method != initial.method ||
        entropy.isNotEmpty ||
        prefix.isNotEmpty ||
        suffix.isNotEmpty ||
        passphrase.isNotEmpty ||
        path != initial.path;
  }

  bool get isFormLocked {
    return status is! MnemonicWalletAccountCreationIdle &&
        status is! MnemonicWalletAccountCreationFailed;
  }

  bool get canSubmit =>
      !isFormLocked &&
      !(method == MnemonicCreationMethod.vanity && hasBackgroundSearch);

  EntropyValidationError? validateEntropy() {
    if (method != MnemonicCreationMethod.customEntropy) return null;
    if (entropy.isEmpty) {
      return EntropyValidationError.invalidLength(expectedLength: hexLength);
    }
    final hex = entropy.trim();
    if (hex.isEmpty || RegExp(r'[^0-9a-fA-F]').hasMatch(hex)) {
      return const EntropyValidationError.invalidHex();
    }
    if (hex.length != hexLength) {
      return EntropyValidationError.invalidLength(expectedLength: hexLength);
    }
    return null;
  }
}
