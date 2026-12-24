import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/block_height.dart';
import '../network/slot.dart';
import 'blockhash.dart';

part 'latest_blockhash.freezed.dart';

/// The blockhash observed at [contextSlot], valid through [lastValidBlockHeight].
@Freezed(copyWith: false)
sealed class LatestBlockhash with _$LatestBlockhash {
  const factory LatestBlockhash({
    required Blockhash blockhash,
    required BlockHeight lastValidBlockHeight,
    required Slot contextSlot,
  }) = _LatestBlockhash;
}
