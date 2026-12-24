import 'package:application/program.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sqlite.dart';

part 'program_idl_search_history_repository.g.dart';

@riverpod
ProgramIdlSearchHistoryRepository programIdlSearchHistoryRepository(Ref ref) {
  return SqliteProgramIdlSearchHistoryRepository(
    ref.watch(walletDatabaseProvider),
  );
}
