import 'package:application/account.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_sol_destination_view_state.freezed.dart';

@freezed
abstract class TransferSolDestinationViewState
    with _$TransferSolDestinationViewState {
  const factory TransferSolDestinationViewState({
    required List<AccountAddress> recent,
    required List<AccountAddress> accounts,
    required bool retrying,
  }) = _TransferSolDestinationViewState;
}
