import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'transaction_return_data.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionReturnData with _$TransactionReturnData {
  factory TransactionReturnData({
    required AccountAddress programId,
    required Uint8List data,
  }) = _TransactionReturnData;

  TransactionReturnData._({required this.programId, required Uint8List data})
    : data = Uint8List.fromList(data).asUnmodifiableView();

  final AccountAddress programId;
  final Uint8List data;
}
