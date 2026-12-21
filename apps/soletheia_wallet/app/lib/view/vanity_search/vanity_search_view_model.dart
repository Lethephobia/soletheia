import 'dart:async';

import 'package:application/application.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'vanity_search_view_state.dart';

part 'vanity_search_view_model.g.dart';

@riverpod
class VanitySearchViewModel extends _$VanitySearchViewModel {
  Completer<void>? _cancellation;

  @override
  VanitySearchViewState build() {
    ref.onDispose(cancelOnDispose);
    return const VanitySearchViewState.idle();
  }

  /// Only a foreground result should trigger account selection and navigation.
  Future<WalletAccount?> start({
    required MnemonicWordlist wordlist,
    required VanityMnemonicWalletAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    if (state is VanitySearchRunning) return null;
    final link = ref.keepAlive();
    final cancellation = _cancellation = Completer<void>();
    state = VanitySearchViewState.running(
      pattern: mode.pattern,
      progress: const VanitySearchProgress(attempts: 0, elapsed: Duration.zero),
    );
    try {
      final creator = ref.read(mnemonicWalletAccountCreatorProvider);
      try {
        final account = await creator.create(
          wordlist: wordlist,
          mode: mode,
          passphrase: passphrase,
          derivationPath: derivationPath,
          vanitySearchCancellation: cancellation.future,
          onVanitySearchProgress: (progress) {
            if (!ref.mounted || cancellation != _cancellation) return;
            if (state case final VanitySearchRunning search) {
              state = search.copyWith(
                progress: progress ?? search.progress,
                canCancel: search.canCancel && progress != null,
              );
            }
          },
        );
        if (!ref.mounted) return null;
        if (state.backgroundSearch == null) return account;
      } on MnemonicWalletAccountCreatorException catch (error) {
        if (!ref.mounted) return null;
        final search = state.backgroundSearch;
        if (search == null) rethrow;
        state = search.copyWith(canCancel: false);
        await completeWalletAccountAddition(
          ref,
          error.walletAccount,
          retrySave: creator.retrySave,
          select: false,
        );
      }
      if (!ref.mounted) return null;
      // The last wallet account may have been deleted during the search.
      if (ref.read(currentWalletAccountAddressProvider).asData?.value == null) {
        await ref.read(currentWalletAccountAddressProvider.notifier).restore();
      }
      if (ref.mounted) {
        state = const VanitySearchViewState.backgroundSucceeded();
      }
      return null;
    } on VanitySearchCancelledException {
      if (ref.mounted && state.backgroundSearch == null) rethrow;
      return null;
    } on Exception {
      if (!ref.mounted) return null;
      if (state.backgroundSearch == null) rethrow;
      state = const VanitySearchViewState.backgroundFailed();
      return null;
    } finally {
      _cancellation = null;
      if (ref.mounted && state is VanitySearchRunning) {
        state = const VanitySearchViewState.idle();
      }
      link.close();
    }
  }

  bool runInBackground() {
    if (state case final VanitySearchRunning search
        when search.canCancel && !search.inBackground) {
      state = search.copyWith(inBackground: true);
      return true;
    }
    return false;
  }

  void cancel() {
    if (state case final VanitySearchRunning search when search.canCancel) {
      state = search.copyWith(canCancel: false);
      cancelOnDispose();
    }
  }

  // Disposal callbacks must not access Riverpod state.
  void cancelOnDispose() {
    final cancellation = _cancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
  }
}
