import '../account/account_address.dart';
import 'fungible_token_holding_request.dart';
import 'fungible_token_holding_window.dart';

abstract interface class FungibleTokenHoldingReader {
  /// Without [requests], return all holdings for operations such as transfers.
  /// With requests, grow a live window of mints without splitting token accounts.
  /// Pass the last window as [previous] when restarting a failed watch.
  Stream<FungibleTokenHoldingWindow> watchByOwner(
    AccountAddress owner, {
    Stream<FungibleTokenHoldingRequest>? requests,
    FungibleTokenHoldingWindow? previous,
  });
}
