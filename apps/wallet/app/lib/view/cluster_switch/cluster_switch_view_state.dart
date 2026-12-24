import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cluster_switch_view_state.freezed.dart';

@freezed
abstract class ClusterSwitchViewState with _$ClusterSwitchViewState {
  const ClusterSwitchViewState._();
  const factory ClusterSwitchViewState({
    required AsyncValue<Cluster> current,
    required AsyncValue<Map<Cluster, RpcEndpoint>> endpoints,
    Cluster? pending,
    @Default(false) bool isSaving,
  }) = _ClusterSwitchViewState;

  Cluster? get selected => pending ?? current.value;

  bool get canApply {
    return !isSaving &&
        current is AsyncData &&
        endpoints is AsyncData &&
        selected != null &&
        selected != current.value;
  }
}
