import '../account/account_address.dart';
import '../network/cluster.dart';
import 'program_idl_search.dart';

abstract interface class ProgramIdlSearchHistoryRepository {
  Stream<List<ProgramIdlSearch>> watchRecent(
    Cluster cluster,
    AccountAddress program,
  );

  Future<void> record(
    Cluster cluster,
    AccountAddress program,
    ProgramIdlSearch search,
  );

  Future<void> remove(
    Cluster cluster,
    AccountAddress program,
    ProgramIdlSearch search,
  );
}
