import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network.dart';
import 'rpc_endpoint_edit_status.dart';
import 'rpc_endpoint_edit_view_state.dart';

part 'rpc_endpoint_edit_view_model.g.dart';

@riverpod
class RpcEndpointEditViewModel extends _$RpcEndpointEditViewModel {
  @override
  RpcEndpointEditViewState build(Cluster cluster) {
    final current = ref.listen(
      rpcEndpointsProvider.select(
        (endpoints) =>
            endpoints.whenData((urls) => urls[cluster]?.value.toString()),
      ),
      (_, next) => state = state.copyWith(current: next),
    );
    return RpcEndpointEditViewState(current: current.read());
  }

  void edit(String text) {
    if (!state.isSaving) state = state.copyWith(draft: text);
  }

  Future<void> save() async {
    if (!state.canSave) return;
    final text = state.text!;
    final endpoint = RpcEndpoint.tryParse(text);
    if (endpoint == null) {
      state = state.copyWith(status: RpcEndpointEditStatus.invalid);
      return;
    }

    state = state.copyWith(status: RpcEndpointEditStatus.saving);
    try {
      await ref.read(rpcEndpointVerifierProvider).verify(cluster, endpoint);
      if (!ref.mounted) return;
      await ref.read(networkRepositoryProvider).saveEndpoint(cluster, endpoint);
      if (ref.mounted) {
        state = state.copyWith(status: RpcEndpointEditStatus.saved);
      }
    } on RpcClusterMismatch {
      if (ref.mounted) {
        state = state.copyWith(status: RpcEndpointEditStatus.mismatch);
      }
    } on RpcVerificationFailed {
      if (ref.mounted) {
        state = state.copyWith(status: RpcEndpointEditStatus.unavailable);
      }
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(status: RpcEndpointEditStatus.failed);
      }
    }
  }
}
