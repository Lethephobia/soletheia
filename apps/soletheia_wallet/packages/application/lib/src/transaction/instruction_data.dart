import 'dart:typed_data';

import 'package:bs58/bs58.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'instruction_data.freezed.dart';

@Freezed(copyWith: false)
sealed class InstructionData with _$InstructionData {
  factory InstructionData(Uint8List bytes) = _InstructionData;

  InstructionData._(Uint8List bytes)
    : bytes = Uint8List.fromList(bytes).asUnmodifiableView();

  final Uint8List bytes;

  String toBase58() => base58.encode(bytes);
}
