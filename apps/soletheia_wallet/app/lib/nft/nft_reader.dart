import 'package:application/network.dart';
import 'package:application/nft.dart';
import 'package:infrastructure/das.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';
import '../token/mint_account_reader.dart';
import '../token/token_account_reader.dart';

part 'nft_reader.g.dart';

@riverpod
NftReader nftReader(Ref ref, RpcEndpoint endpoint) {
  return DasNftReader(
    ref.watch(jsonRpcClientProvider(endpoint)),
    accountReader: ref.watch(tokenAccountReaderProvider(endpoint)),
    mintReader: ref.watch(mintAccountReaderProvider(endpoint)),
  );
}
