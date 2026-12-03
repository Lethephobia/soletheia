import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_data.freezed.dart';

@Freezed(copyWith: false)
sealed class AccountData with _$AccountData {
  factory AccountData(Uint8List bytes) = _AccountData;

  AccountData._(Uint8List bytes)
    : bytes = Uint8List.fromList(bytes).asUnmodifiableView();

  final Uint8List bytes;
  int get space => bytes.length;
}
