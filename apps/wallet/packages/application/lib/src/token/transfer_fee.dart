import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/epoch.dart';
import 'token_amount.dart';
import 'transfer_fee_basis_points.dart';

part 'transfer_fee.freezed.dart';

@freezed
sealed class TransferFee with _$TransferFee {
  const factory TransferFee({
    required Epoch epoch,
    required TokenAmount maximumFee,
    required TransferFeeBasisPoints transferFeeBasisPoints,
  }) = _TransferFee;
}
