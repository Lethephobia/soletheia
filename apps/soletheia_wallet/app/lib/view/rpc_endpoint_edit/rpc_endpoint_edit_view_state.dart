import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'rpc_endpoint_edit_status.dart';

part 'rpc_endpoint_edit_view_state.freezed.dart';

@freezed
abstract class RpcEndpointEditViewState with _$RpcEndpointEditViewState {
  const RpcEndpointEditViewState._();

  const factory RpcEndpointEditViewState({
    required AsyncValue<String?> current,
    String? draft,
    @Default(RpcEndpointEditStatus.idle) RpcEndpointEditStatus status,
  }) = _RpcEndpointEditViewState;

  String? get text => draft ?? current.value;

  bool get hasChanges => draft != null && draft != current.value;

  bool get isSaving => status == RpcEndpointEditStatus.saving;

  bool get canSave => !isSaving && current.value != null;
}
