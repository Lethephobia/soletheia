import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network.dart';
import 'rpc_endpoint_edit_status.dart';

part 'rpc_endpoint_edit_view_model.g.dart';

@riverpod
class RpcEndpointEditViewModel extends _$RpcEndpointEditViewModel {
  @override
  RpcEndpointEditStatus build(Cluster cluster) => RpcEndpointEditStatus.idle;

  Future<void> save(String text) async {
    if (state == RpcEndpointEditStatus.saving) return;
    final endpoint = RpcEndpoint.tryParse(text);
    if (endpoint == null) {
      state = RpcEndpointEditStatus.invalid;
      return;
    }

    state = RpcEndpointEditStatus.saving;
    try {
      await ref.read(rpcEndpointVerifierProvider).verify(cluster, endpoint);
      if (!ref.mounted) return;
      await ref.read(networkRepositoryProvider).saveEndpoint(cluster, endpoint);
      if (ref.mounted) state = RpcEndpointEditStatus.saved;
    } on RpcClusterMismatch {
      if (ref.mounted) state = RpcEndpointEditStatus.mismatch;
    } on RpcVerificationFailed {
      if (ref.mounted) state = RpcEndpointEditStatus.unavailable;
    } on Exception {
      if (ref.mounted) state = RpcEndpointEditStatus.failed;
    }
  }
}
