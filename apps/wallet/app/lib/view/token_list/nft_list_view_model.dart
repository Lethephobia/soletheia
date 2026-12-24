import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../nft.dart';
import '../../wallet_account.dart';

part 'nft_list_view_model.g.dart';

@riverpod
class NftListViewModel extends _$NftListViewModel {
  @override
  AsyncValue<List<Nft>> build({AccountAddress? owner}) {
    return switch (ref.watch(currentWalletAccountNetworkQueryProvider)) {
      AsyncData(value: final query?) => ref.watch(
        ownedNftsProvider(query, owner ?? query.address),
      ),
      AsyncData() => const AsyncData([]),
      AsyncLoading() => const AsyncLoading(),
      AsyncError(:final error, :final stackTrace) => AsyncError(
        error,
        stackTrace,
      ),
    };
  }
}
