import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../vanity.dart';
import '../../wallet_account.dart';
import '../vanity_search.dart';
import 'mnemonic_creation_method.dart';
import 'mnemonic_wallet_account_creation_status.dart';
import 'mnemonic_wallet_account_creation_view_state.dart';

part 'mnemonic_wallet_account_creation_view_model.g.dart';

@riverpod
class MnemonicWalletAccountCreationViewModel
    extends _$MnemonicWalletAccountCreationViewModel {
  ProviderSubscription<AsyncValue<double?>>? _rateSubscription;
  VanitySearchViewModel? _foregroundSearch;

  @override
  MnemonicWalletAccountCreationViewState build() {
    ref.onDispose(() => _foregroundSearch?.cancelOnDispose());
    final search = ref.listen(vanitySearchViewModelProvider, (_, next) {
      final background = next.backgroundSearch != null;
      if (state.hasBackgroundSearch != background) {
        state = state.copyWith(hasBackgroundSearch: background);
      }
      if (next is VanitySearchRunning && !background) {
        _updateSearchProgress(next.canCancel ? next.progress : null);
      }
    });
    return MnemonicWalletAccountCreationViewState(
      hasBackgroundSearch: search.read().backgroundSearch != null,
    );
  }

  void cancelVanitySearch() {
    _foregroundSearch?.cancel();
  }

  bool runInBackground() {
    if (_foregroundSearch?.runInBackground() != true) return false;
    _foregroundSearch = null;
    state = state.copyWith(passphrase: '', entropy: '');
    return true;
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
    state = pending.copyWith(
      status: mode is VanityMnemonicWalletAccountCreationMode
          ? const MnemonicWalletAccountCreationStatus.searching(
              VanitySearchProgress(attempts: 0, elapsed: Duration.zero),
            )
          : const MnemonicWalletAccountCreationStatus.creating(),
    );
    final service = ref.read(mnemonicWalletAccountCreatorProvider);
    try {
      WalletAccount walletAccount;
      var needsSave = false;
      try {
        final passphrase = MnemonicPassphrase(pending.passphrase);
        if (mode is VanityMnemonicWalletAccountCreationMode) {
          final search = ref.read(vanitySearchViewModelProvider.notifier);
          _foregroundSearch = search;
          final result = await search.start(
            wordlist: pending.wordlist,
            mode: mode,
            passphrase: passphrase,
            derivationPath: path,
          );
          if (result == null) return;
          walletAccount = result;
        } else {
          walletAccount = await service.create(
            wordlist: pending.wordlist,
            mode: mode,
            passphrase: passphrase,
            derivationPath: path,
          );
        }
      } on MnemonicWalletAccountCreatorException catch (error) {
        walletAccount = error.walletAccount;
        needsSave = true;
      } finally {
        _foregroundSearch = null;
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicWalletAccountCreationStatus.saving(),
        passphrase: '',
        entropy: '',
      );
      await completeWalletAccountAddition(
        ref,
        walletAccount,
        retrySave: needsSave ? service.retrySave : null,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountCreationStatus.succeeded(
          walletAccount.mnemonicDerivation!.mnemonicId,
        ),
      );
    } on VanitySearchCancelledException {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicWalletAccountCreationStatus.idle(),
      );
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicWalletAccountCreationStatus.creationFailed(),
      );
    }
  }

  void _updateSearchProgress(VanitySearchProgress? progress) {
    if (!ref.mounted || state.status is! MnemonicWalletAccountSearching) return;
    state = state.copyWith(
      status: progress == null
          ? const MnemonicWalletAccountCreationStatus.creating()
          : MnemonicWalletAccountCreationStatus.searching(progress),
    );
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
