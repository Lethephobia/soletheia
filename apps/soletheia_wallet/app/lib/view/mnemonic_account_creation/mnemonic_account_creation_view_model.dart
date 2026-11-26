import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import '../../vanity.dart';
import 'mnemonic_account_creation_status.dart';
import 'mnemonic_account_creation_view_state.dart';
import 'mnemonic_creation_method.dart';

part 'mnemonic_account_creation_view_model.g.dart';

@riverpod
class MnemonicAccountCreationViewModel
    extends _$MnemonicAccountCreationViewModel {
  Completer<void>? _vanitySearchCancellation;
  ProviderSubscription<AsyncValue<double?>>? _rateSubscription;

  @override
  MnemonicAccountCreationViewState build() {
    ref.onDispose(cancelVanitySearch);
    return const MnemonicAccountCreationViewState();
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
      status: const MnemonicAccountCreationStatus.idle(),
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
      status: const MnemonicAccountCreationStatus.idle(),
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
        status: const MnemonicAccountCreationStatus.idle(),
      );
    }
  }

  void selectWordCount(MnemonicWordCount value) {
    if (!state.isFormLocked) {
      state = state.copyWith(
        wordCount: value,
        entropyError: null,
        status: const MnemonicAccountCreationStatus.idle(),
      );
    }
  }

  void setEntropy(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      entropy: value,
      entropyError: null,
      status: const MnemonicAccountCreationStatus.idle(),
    );
  }

  void setPassphrase(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      passphrase: value,
      status: const MnemonicAccountCreationStatus.idle(),
    );
  }

  void setPath(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      path: value,
      pathError: null,
      status: const MnemonicAccountCreationStatus.idle(),
    );
  }

  Future<void> createAccount() async {
    if (!state.canSubmit) return;
    final pending = state;
    if (pending.status case MnemonicAccountSaveFailed(:final account)) {
      state = pending.copyWith(
        status: MnemonicAccountCreationStatus.saving(account),
      );
      await _completeCreation(() async {
        await ref.read(mnemonicAccountCreatorProvider).retrySave(account);
        return account;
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
    MnemonicAccountCreationMode? mode;
    switch (pending.method) {
      case MnemonicCreationMethod.random:
        mode = MnemonicAccountCreationMode.random(pending.wordCount);
      case MnemonicCreationMethod.customEntropy:
        if (entropyError == null) {
          mode = MnemonicAccountCreationMode.entropy(_parseEntropy(pending));
        }
      case MnemonicCreationMethod.vanity:
        try {
          final pattern = VanityAddressPattern(
            prefix: pending.prefix,
            suffix: pending.suffix,
          );
          if ((pending.vanityEstimate?.matchProbability ?? 0) > 0) {
            mode = MnemonicAccountCreationMode.vanity(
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
    final cancellation = mode is VanityMnemonicAccountCreationMode
        ? Completer<void>()
        : null;
    _vanitySearchCancellation = cancellation;
    state = pending.copyWith(
      status: cancellation == null
          ? const MnemonicAccountCreationStatus.creating()
          : const MnemonicAccountCreationStatus.searching(
              VanitySearchProgress(attempts: 0, elapsed: Duration.zero),
            ),
    );
    final creationMode = mode;
    final derivationPath = path;
    await _completeCreation(() {
      return ref
          .read(mnemonicAccountCreatorProvider)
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
    if (!ref.mounted || state.status is! MnemonicAccountSearching) return;
    state = state.copyWith(
      status: progress == null
          ? const MnemonicAccountCreationStatus.creating()
          : MnemonicAccountCreationStatus.searching(progress),
    );
  }

  Future<void> _completeCreation(Future<Account> Function() operation) async {
    try {
      final selection = ref.read(currentAccountAddressProvider.notifier);
      final account = await operation();
      try {
        await selection.select(account.address);
      } on Exception catch (error) {
        throw MnemonicAccountCreatorException(account, error);
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicAccountCreationStatus.succeeded(
          account.mnemonicDerivation!.mnemonicId,
        ),
        passphrase: '',
        entropy: '',
      );
    } on VanitySearchCancelledException {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicAccountCreationStatus.idle(),
      );
    } on MnemonicAccountCreatorException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicAccountCreationStatus.saveFailed(error.account),
        passphrase: '',
        entropy: '',
      );
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicAccountCreationStatus.creationFailed(),
      );
    }
  }

  static MnemonicEntropy _parseEntropy(MnemonicAccountCreationViewState form) {
    final hex = form.entropy.trim();
    final bytes = Uint8List(form.wordCount.entropyBytes);
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return MnemonicEntropy.forWordCount(form.wordCount, bytes);
  }
}
