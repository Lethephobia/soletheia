import 'latest_blockhash.dart';

abstract interface class BlockhashReader {
  /// Fetches a blockhash and its expiry from the same RPC observation.
  Future<LatestBlockhash> fetchLatest();
}
