import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import '../../network.dart';
import '../../nft.dart';
import '../../token/current_token_owner_query.dart';

part 'nft_list_view_model.g.dart';

@riverpod
class NftListViewModel extends _$NftListViewModel {
  @override
  AsyncValue<List<Nft>> build() {
    return switch (ref.watch(currentTokenOwnerQueryProvider)) {
      AsyncData(value: final query?) => ref.watch(ownedNftsProvider(query)),
      AsyncData() => const AsyncData([]),
      AsyncLoading() => const AsyncLoading(),
      AsyncError(:final error, :final stackTrace) => AsyncError(
        error,
        stackTrace,
      ),
    };
  }

  void retry() {
    final query = ref.read(currentTokenOwnerQueryProvider);
    if (query case AsyncData(value: final selection?)) {
      ref.invalidate(ownedNftsProvider(selection));
    } else {
      if (ref.read(currentAccountAddressProvider).hasError) {
        ref.invalidate(currentAccountAddressProvider);
      }
      if (ref.read(currentClusterProvider).hasError) {
        ref.invalidate(currentClusterProvider);
      }
      if (ref.read(rpcEndpointsProvider).hasError) {
        ref.invalidate(rpcEndpointsProvider);
      }
    }
  }
}
