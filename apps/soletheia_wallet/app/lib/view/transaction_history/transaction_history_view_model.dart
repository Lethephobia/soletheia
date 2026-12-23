import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderDisposedException;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/retry_backoff.dart';
import '../../transaction/account_transaction_history.dart';
import '../../transaction/latest_transaction_history.dart';
import '../../transaction/transaction_history_reader.dart';
import '../../wallet_account.dart';
import 'transaction_history_filter_view_model.dart';
import 'transaction_history_view_state.dart';

part 'transaction_history_view_model.g.dart';

@riverpod
class TransactionHistoryViewModel extends _$TransactionHistoryViewModel {
  @override
  TransactionHistoryViewState build({AccountAddress? historyAddress}) {
    switch (ref.watch(currentWalletAccountNetworkQueryProvider)) {
      case AsyncData(value: final query?):
        final provider = switch (historyAddress) {
          final address? => accountTransactionHistoryProvider(address),
          null => latestTransactionHistoryProvider(
            query,
            ref.watch(transactionHistoryFilterViewModelProvider)?.address ??
                query.address,
          ),
        };
        final latest = ref.listen(provider, (_, next) {
          final oldBoundary = state.latest.value?.endCursor;
          if (next case AsyncData(:final value)
              when oldBoundary != null && value.endCursor != oldBoundary) {
            // A refresh or a fork replaced the boundary used by older pages.
            state = state.copyWith(
              latest: next,
              older: null,
              isLoadingOlder: false,
            );
          } else {
            state = state.copyWith(latest: next);
          }
        });
        return TransactionHistoryViewState(latest: latest.read());
      case AsyncData():
        return const TransactionHistoryViewState(
          latest: AsyncData(
            TransactionHistoryWindow(
              entries: [],
              hasOlder: false,
              hasNewer: false,
            ),
          ),
        );
      case AsyncLoading():
        return const TransactionHistoryViewState(latest: AsyncLoading());
      case AsyncError(:final error, :final stackTrace):
        return TransactionHistoryViewState(
          latest: AsyncError(error, stackTrace),
        );
    }
  }

  Future<void> refresh() async {
    final address = historyAddress;
    if (address == null || !state.latest.hasValue || state.latest.isLoading) {
      return;
    }
    final request = ref.refresh(
      accountTransactionHistoryProvider(address).future,
    );
    try {
      await request;
    } on ProviderDisposedException {
      // Leaving the account during a retry cancels the pending refresh.
      return;
    }
  }

  // A signature notification can precede both getSignaturesForAddress and
  // getTransaction. Keep its outcome without inventing a history row or slot.
  void recordSubmission(
    TransactionSignature signature,
    TransactionConfirmation confirmation,
  ) {
    state = state.copyWith(
      lastSubmission: (signature: signature, confirmation: confirmation),
    );
  }

  Future<void> loadOlder() async {
    final requestRef = ref;
    final address =
        historyAddress ??
        requestRef.read(transactionHistoryFilterViewModelProvider)?.address;
    final cursor = state.endCursor;
    if (address == null ||
        cursor == null ||
        !state.hasOlder ||
        state.isLoadingOlder) {
      return;
    }
    final reader = requestRef.read(transactionHistoryReaderProvider);
    state = state.copyWith(isLoadingOlder: true);
    var attempt = 0;
    while (requestRef.mounted && state.endCursor == cursor) {
      try {
        final page = await reader.fetchByAddress(
          address,
          window: TransactionHistoryWindowRequest.olderThan(cursor),
        );
        if (!requestRef.mounted || state.endCursor != cursor) return;
        final older = state.older;
        state = state.copyWith(
          older: page.copyWith(
            entries: [...?older?.entries, ...page.entries],
            hasOlder:
                page.hasOlder &&
                page.endCursor != null &&
                page.endCursor != cursor,
          ),
          isLoadingOlder: false,
        );
        return;
      } on TransactionHistoryReaderException {
        if (!await RetryBackoff.wait(requestRef, attempt++)) return;
      }
    }
  }
}
