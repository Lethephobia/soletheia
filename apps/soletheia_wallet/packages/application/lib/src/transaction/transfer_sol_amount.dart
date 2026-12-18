import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';

part 'transfer_sol_amount.freezed.dart';

/// The user's intent before fees and other SOL expenses are known.
@Freezed(copyWith: false)
sealed class TransferSolAmount with _$TransferSolAmount {
  const factory TransferSolAmount.fixed(Lamports lamports) =
      FixedTransferSolAmount;

  const factory TransferSolAmount.max() = MaxTransferSolAmount;
}
