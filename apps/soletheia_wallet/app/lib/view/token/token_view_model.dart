import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import '../../network.dart';
import '../../token.dart';

part 'token_view_model.g.dart';

@riverpod
class TokenViewModel extends _$TokenViewModel {
  @override
  Stream<TokenBalances?> build() {
    final owner = ref.watch(currentAccountAddressProvider).requireValue;
    if (owner == null) return Stream.value(null);
    final cluster = ref.watch(currentClusterProvider).requireValue;
    final endpoint =
        ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
        cluster.defaultEndpoint;
    return ref.watch(tokenBalanceReaderProvider(endpoint)).watch(owner);
  }
}
