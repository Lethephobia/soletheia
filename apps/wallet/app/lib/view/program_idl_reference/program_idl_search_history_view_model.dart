import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network.dart';
import '../../program.dart';
import '../../retry/retry_read.dart';

part 'program_idl_search_history_view_model.g.dart';

@Riverpod(retry: retryRead)
class ProgramIdlSearchHistoryViewModel
    extends _$ProgramIdlSearchHistoryViewModel {
  @override
  Stream<List<ProgramIdlSearch>> build(String programId) {
    final cluster = ref.watch(currentClusterProvider).value;
    if (cluster == null) return const Stream.empty();
    return ref
        .watch(programIdlSearchHistoryRepositoryProvider)
        .watchRecent(
          cluster,
          AccountAddress.fromBase58(programId),
        );
  }

  Future<void> record(ProgramIdlSearch search) {
    return ref
        .read(programIdlSearchHistoryRepositoryProvider)
        .record(
          ref.read(currentClusterProvider).requireValue,
          AccountAddress.fromBase58(programId),
          search,
        );
  }

  Future<void> remove(ProgramIdlSearch search) {
    return ref
        .read(programIdlSearchHistoryRepositoryProvider)
        .remove(
          ref.read(currentClusterProvider).requireValue,
          AccountAddress.fromBase58(programId),
          search,
        );
  }
}
