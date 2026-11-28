import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network.dart';
import 'cluster_switch_view_state.dart';

part 'cluster_switch_view_model.g.dart';

@riverpod
class ClusterSwitchViewModel extends _$ClusterSwitchViewModel {
  @override
  ClusterSwitchViewState build() {
    final current = ref.listen(currentClusterProvider, (_, next) {
      state = state.copyWith(current: next);
    });
    final endpoints = ref.listen(rpcEndpointsProvider, (_, next) {
      state = state.copyWith(endpoints: next);
    });
    return ClusterSwitchViewState(
      current: current.read(),
      endpoints: endpoints.read(),
    );
  }

  void select(Cluster? cluster) {
    if (!state.isSaving) state = state.copyWith(pending: cluster);
  }

  Future<bool> apply() async {
    if (!state.canApply) return false;
    final selected = state.selected!;
    state = state.copyWith(isSaving: true);
    try {
      await ref.read(currentClusterProvider.notifier).select(selected);
      return true;
    } finally {
      if (ref.mounted) state = state.copyWith(isSaving: false);
    }
  }

  void retry() {
    if (state.current.hasError) ref.invalidate(currentClusterProvider);
    if (state.endpoints.hasError) ref.invalidate(rpcEndpointsProvider);
  }
}
