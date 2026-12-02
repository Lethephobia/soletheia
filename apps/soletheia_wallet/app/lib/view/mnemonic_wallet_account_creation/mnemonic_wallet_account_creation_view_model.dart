import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../vanity.dart';
import '../../wallet_account.dart';
import 'mnemonic_creation_method.dart';
import 'mnemonic_wallet_account_creation_status.dart';
import 'mnemonic_wallet_account_creation_view_state.dart';

part 'mnemonic_wallet_account_creation_view_model.g.dart';

@riverpod
class MnemonicWalletAccountCreationViewModel
    extends _$MnemonicWalletAccountCreationViewModel {
  Completer<void>? _vanitySearchCancellation;
  ProviderSubscription<AsyncValue<double?>>? _rateSubscription;

  @override
  MnemonicWalletAccountCreationViewState build() {
    ref.onDispose(cancelVanitySearch);
    return const MnemonicWalletAccountCreationViewState();
  }

  void cancelVanitySearch() {
    final cancellation = _vanitySearchCancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
  }

  void selectMethod(MnemonicCreationMethod method) {
    if (state.isFormLocked || state.method == method) return;
    if (method == MnemonicCreationMethod.vanity) {
      _rateSubscription ??= ref.listen(vanitySearchRateProvider, (_, next) {
        if (next case AsyncData(:final value?) when ref.mounted) {
          state = state.copyWith(
            vanityEstimate: _estimate(state.prefix, state.suffix, value),
          );
        }
      });
    }
    state = state.copyWith(
      method: method,
      vanityEstimate: _estimate(
        state.prefix,
        state.suffix,
        _rateSubscription?.read().asData?.value,
      ),
      entropyError: null,
      patternError: null,
      status: const MnemonicWalletAccountCreationStatus.idle(),
    );
  }

  void setPrefix(String value) => _setPattern(value, state.suffix);

  void setSuffix(String value) => _setPattern(state.prefix, value);

  void _setPattern(String prefix, String suffix) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      prefix: prefix,
      suffix: suffix,
      vanityEstimate: _estimate(
        prefix,
        suffix,
        _rateSubscription?.read().asData?.value,
      ),
      patternError: null,
      status: const MnemonicWalletAccountCreationStatus.idle(),
    );
  }

  VanitySearchEstimate? _estimate(String prefix, String suffix, double? rate) {
    try {
      return ref
          .read(vanitySearchEstimatorProvider)
          .estimate(
            VanityAddressPattern(prefix: prefix, suffix: suffix),
            attemptsPerSecond: rate,
          );
    } on VanityAddressPatternException {
      // Report incomplete or invalid input when Create is pressed.
      return null;
    }
  }

  void selectWordlist(MnemonicWordlist? value) {
    if (!state.isFormLocked && value != null) {
      state = state.copyWith(
        wordlist: value,
        status: const MnemonicWalletAccountCreationStatus.idle(),
      );
    }
  }

  void selectWordCount(MnemonicWordCount value) {
    if (!state.isFormLocked) {
      state = state.copyWith(
        wordCount: value,
        entropyError: null,
        status: const MnemonicWalletAccountCreationStatus.idle(),
      );
    }
  }

  void setEntropy(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      entropy: value,
      entropyError: null,
      status: const MnemonicWalletAccountCreationStatus.idle(),
    );
  }

  void setPassphrase(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      passphrase: value,
      status: const MnemonicWalletAccountCreationStatus.idle(),
    );
  }

  void setPath(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      path: value,
      pathError: null,
      status: const MnemonicWalletAccountCreationStatus.idle(),
    );
  }

  Future<void> createWalletAccount() async {
    if (!state.canSubmit) return;
    final pending = state;
    if (pending.status case MnemonicWalletAccountSaveFailed(
      :final walletAccount,
    )) {
      state = pending.copyWith(
        status: MnemonicWalletAccountCreationStatus.saving(walletAccount),
      );
      await _completeCreation(() async {
        await ref
            .read(mnemonicWalletAccountCreatorProvider)
            .retrySave(walletAccount);
        return walletAccount;
      });
      return;
    }
    final entropyError = pending.validateEntropy();
    DerivationPath? path;
    DerivationPathException? pathError;
    try {
      path = DerivationPath.parse(pending.path);
    } on DerivationPathException catch (error) {
      pathError = error;
    }
    VanityAddressPatternException? patternError;
    MnemonicWalletAccountCreationMode? mode;
    switch (pending.method) {
      case MnemonicCreationMethod.random:
        mode = MnemonicWalletAccountCreationMode.random(pending.wordCount);
      case MnemonicCreationMethod.customEntropy:
        if (entropyError == null) {
          mode = MnemonicWalletAccountCreationMode.entropy(
            _parseEntropy(pending),
          );
        }
      case MnemonicCreationMethod.vanity:
        try {
          final pattern = VanityAddressPattern(
            prefix: pending.prefix,
            suffix: pending.suffix,
          );
          if ((pending.vanityEstimate?.matchProbability ?? 0) > 0) {
            mode = MnemonicWalletAccountCreationMode.vanity(
              wordCount: pending.wordCount,
              pattern: pattern,
            );
          }
        } on VanityAddressPatternException catch (error) {
          patternError = error;
        }
    }
    if (path == null || mode == null) {
      state = pending.copyWith(
        pathError: pathError,
        entropyError: entropyError,
        patternError: patternError,
      );
      return;
    }
    final cancellation = mode is VanityMnemonicWalletAccountCreationMode
        ? Completer<void>()
        : null;
    _vanitySearchCancellation = cancellation;
    state = pending.copyWith(
      status: cancellation == null
          ? const MnemonicWalletAccountCreationStatus.creating()
          : const MnemonicWalletAccountCreationStatus.searching(
              VanitySearchProgress(attempts: 0, elapsed: Duration.zero),
            ),
    );
    final creationMode = mode;
    final derivationPath = path;
    await _completeCreation(() {
      return ref
          .read(mnemonicWalletAccountCreatorProvider)
          .create(
            wordlist: pending.wordlist,
            mode: creationMode,
            passphrase: MnemonicPassphrase(pending.passphrase),
            derivationPath: derivationPath,
            vanitySearchCancellation: cancellation?.future,
            onVanitySearchProgress: cancellation == null
                ? null
                : _updateSearchProgress,
          );
    });
    _vanitySearchCancellation = null;
  }

  void _updateSearchProgress(VanitySearchProgress? progress) {
    if (!ref.mounted || state.status is! MnemonicWalletAccountSearching) return;
    state = state.copyWith(
      status: progress == null
          ? const MnemonicWalletAccountCreationStatus.creating()
          : MnemonicWalletAccountCreationStatus.searching(progress),
    );
  }

  Future<void> _completeCreation(
    Future<WalletAccount> Function() operation,
  ) async {
    try {
      final selection = ref.read(currentWalletAccountAddressProvider.notifier);
      final walletAccount = await operation();
      try {
        await selection.select(walletAccount.address);
      } on Exception catch (error) {
        throw MnemonicWalletAccountCreatorException(walletAccount, error);
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountCreationStatus.succeeded(
          walletAccount.mnemonicDerivation!.mnemonicId,
        ),
        passphrase: '',
        entropy: '',
      );
    } on VanitySearchCancelledException {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicWalletAccountCreationStatus.idle(),
      );
    } on MnemonicWalletAccountCreatorException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountCreationStatus.saveFailed(
          error.walletAccount,
        ),
        passphrase: '',
        entropy: '',
      );
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicWalletAccountCreationStatus.creationFailed(),
      );
    }
  }

  static MnemonicEntropy _parseEntropy(
    MnemonicWalletAccountCreationViewState form,
  ) {
    final hex = form.entropy.trim();
    final bytes = Uint8List(form.wordCount.entropyBytes);
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return MnemonicEntropy.forWordCount(form.wordCount, bytes);
  }
}
