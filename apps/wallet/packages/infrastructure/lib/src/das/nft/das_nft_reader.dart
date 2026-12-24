import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';

import '../../json_rpc/json_rpc_client.dart';
import 'das_nft_reader_config.dart';
import 'das_nft_watch.dart';

class DasNftReader implements NftReader {
  const DasNftReader(
    this._client, {
    required this.accountReader,
    required this.mintReader,
    this.config = const DasNftReaderConfig(),
  });

  final JsonRpcClient _client;
  final TokenAccountReader accountReader;
  final MintAccountReader mintReader;
  final DasNftReaderConfig config;

  @override
  Stream<List<Nft>> watchByOwner(AccountAddress owner) {
    if (config.refreshInterval <= Duration.zero) {
      throw ArgumentError.value(config.refreshInterval, 'refreshInterval');
    }
    return DasNftWatch(
      _client,
      accountReader,
      mintReader,
      owner,
      config,
    ).stream;
  }
}
