import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'inscription_data.freezed.dart';

@Freezed(copyWith: false)
sealed class InscriptionData with _$InscriptionData {
  factory InscriptionData(Uint8List bytes) = _InscriptionData;

  InscriptionData._(Uint8List bytes)
    : bytes = Uint8List.fromList(bytes).asUnmodifiableView();

  final Uint8List bytes;
}
