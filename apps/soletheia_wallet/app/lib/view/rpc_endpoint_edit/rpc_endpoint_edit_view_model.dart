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
    final uri = Uri.tryParse(text.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !(uri.isScheme('https') || uri.isScheme('http')) ||
        uri.hasFragment) {
      state = RpcEndpointEditStatus.invalid;
      return;
    }

    state = RpcEndpointEditStatus.saving;
    try {
      await ref.read(rpcEndpointVerifierProvider).verify(cluster, uri);
      if (!ref.mounted) return;
      await ref.read(networkRepositoryProvider).saveEndpoint(cluster, uri);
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
