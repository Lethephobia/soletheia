import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network.dart';
import '../../transaction/latest_transaction_history.dart';
import '../../transaction/transaction_history_reader.dart';
import '../../wallet_account.dart';
import 'transaction_history_view_state.dart';

part 'transaction_history_view_model.g.dart';

@riverpod
class TransactionHistoryViewModel extends _$TransactionHistoryViewModel {
  @override
  TransactionHistoryViewState build() {
    switch (ref.watch(currentWalletAccountNetworkQueryProvider)) {
      case AsyncData(value: final query?):
        final provider = latestTransactionHistoryProvider(query);
        final latest = ref.listen(provider, (_, next) {
          final oldBoundary = state.latest.value?.endCursor;
          if (next case AsyncData(:final value)
              when oldBoundary != null && value.endCursor != oldBoundary) {
            // A fork replaced the boundary used by the older pages.
            state = TransactionHistoryViewState(latest: next);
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

  Future<void> loadOlder() async {
    final requestRef = ref;
    final query = requestRef
        .read(currentWalletAccountNetworkQueryProvider)
        .asData
        ?.value;
    final cursor = state.endCursor;
    if (query == null ||
        cursor == null ||
        !state.hasOlder ||
        state.loadingOlder.isLoading) {
      return;
    }
    final reader = requestRef.read(
      transactionHistoryReaderProvider(query.endpoint),
    );
    state = state.copyWith(loadingOlder: const AsyncLoading());
    try {
      final page = await reader.fetchByAddress(
        query.address,
        window: TransactionHistoryWindowRequest.olderThan(cursor),
      );
      if (!requestRef.mounted || state.endCursor != cursor) return;
      final older = state.older;
      state = state.copyWith(
        older: older == null
            ? page
            : page.copyWith(entries: [...older.entries, ...page.entries]),
        loadingOlder: const AsyncData(null),
      );
    } on TransactionHistoryReaderException catch (error, stack) {
      if (requestRef.mounted && state.endCursor == cursor) {
        state = state.copyWith(loadingOlder: AsyncError(error, stack));
      }
    }
  }

  void retry() {
    final query = ref
        .read(currentWalletAccountNetworkQueryProvider)
        .asData
        ?.value;
    if (query != null) {
      ref.invalidate(latestTransactionHistoryProvider(query));
      return;
    }
    if (ref.read(currentWalletAccountAddressProvider).hasError) {
      ref.invalidate(currentWalletAccountAddressProvider);
    }
    if (ref.read(currentClusterProvider).hasError) {
      ref.invalidate(currentClusterProvider);
    }
    if (ref.read(rpcEndpointsProvider).hasError) {
      ref.invalidate(rpcEndpointsProvider);
    }
  }
}
