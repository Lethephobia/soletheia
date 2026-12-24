import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';
import 'program_idl.dart';

part 'program_idl_view_model.g.dart';

@riverpod
AsyncValue<ProgramIdl?> programIdlViewModel(Ref ref, String programId) {
  final cluster = ref.watch(currentClusterProvider).value;
  final endpoint = ref.watch(currentRpcEndpointProvider).value;
  if (cluster == null || endpoint == null) return const AsyncLoading();
  return ref.watch(
    programIdlProvider(programId, cluster: cluster, endpoint: endpoint),
  );
}
