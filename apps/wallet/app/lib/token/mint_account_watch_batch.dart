import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/address_watch_batch.dart';
import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import 'mint_account_reader.dart';
import 'token_display_info_query.dart';

part 'mint_account_watch_batch.g.dart';

@riverpod
AddressWatchBatch<({MintAccount mint, TokenDisplayInfoQuery query})>
mintAccountWatchBatch(Ref ref) {
  final cluster = ref.watch(currentClusterProvider).requireValue;
  ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(mintAccountReaderProvider);
  return AddressWatchBatch((addresses) {
    final mints = addresses.map(MintAccountAddress.new).toSet();
    return reader.watchMany(mints).map((accounts) {
      // Keep display resolution batched even when each row watches one mint.
      final query = TokenDisplayInfoQuery(
        cluster,
        accounts.values.where((mint) => !mint.isNonFungible).toSet(),
      );
      return {
        for (final mint in accounts.values)
          mint.address.value: (mint: mint, query: query),
      };
    });
  });
}
