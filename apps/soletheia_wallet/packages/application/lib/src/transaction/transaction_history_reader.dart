import '../account/account_address.dart';
import 'transaction_history_window.dart';
import 'transaction_history_window_request.dart';

abstract interface class TransactionHistoryReader {
  /// Reads the page immediately adjacent to a cursor, or the latest page.
  Future<TransactionHistoryWindow> fetchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  });

  /// Watches the requested window for transactions mentioning [address].
  ///
  /// A latest window retains its loaded history and grows as entries arrive.
  /// A cursor-based window tracks the nearest [TransactionHistoryWindowRequest.limit]
  /// entries on the requested side of that cursor.
  Stream<TransactionHistoryWindow> watchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  });
}
