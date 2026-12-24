import '../network/block_height.dart';

abstract interface class BlockhashExpirationReader {
  /// Emits whether the finalized block height has passed [lastValidBlockHeight].
  /// Closes after emitting true.
  Stream<bool> watch({required BlockHeight lastValidBlockHeight});
}
