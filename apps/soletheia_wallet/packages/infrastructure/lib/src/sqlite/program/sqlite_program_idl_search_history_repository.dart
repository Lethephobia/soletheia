import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:uuid/uuid.dart';

import '../wallet_database.dart' as db;

class SqliteProgramIdlSearchHistoryRepository
    implements ProgramIdlSearchHistoryRepository {
  const SqliteProgramIdlSearchHistoryRepository(this._database);

  static const _maxEntries = 10;
  static const _query = 'query';
  static const _nestedInstruction = 'instructionPath';

  final db.WalletDatabase _database;

  @override
  Stream<List<ProgramIdlSearch>> watchRecent(
    Cluster cluster,
    AccountAddress program,
  ) {
    return _database.recentIdlSearches(cluster.name, program.bytes).watch().map(
      (rows) {
        return [
          for (final row in rows) _decode(row.kind, row.value),
        ];
      },
    );
  }

  @override
  Future<void> record(
    Cluster cluster,
    AccountAddress program,
    ProgramIdlSearch search,
  ) {
    final (kind, value) = _encode(search);
    return _database.transaction(() async {
      await _database.recordIdlSearch(
        const Uuid().v4obj().toBytes(),
        cluster.name,
        program.bytes,
        kind,
        value,
      );
      await _database.pruneIdlSearches(
        cluster.name,
        program.bytes,
        _maxEntries,
      );
    });
  }

  @override
  Future<void> remove(
    Cluster cluster,
    AccountAddress program,
    ProgramIdlSearch search,
  ) async {
    final (kind, value) = _encode(search);
    await _database.removeIdlSearch(cluster.name, program.bytes, kind, value);
  }

  static (String, String) _encode(ProgramIdlSearch search) {
    switch (search) {
      case ProgramIdlSearchQuery(:final text):
        return (_query, text);
      case ProgramIdlSearchEntry(:final category, :final id):
        if (category == ProgramIdlCategory.instructions) {
          final path = id.instructionPath;
          if (path.length > 1) return (_nestedInstruction, jsonEncode(path));
          return (category.name, path.single);
        }
        return (category.name, id.value);
    }
  }

  static ProgramIdlSearch _decode(String kind, String value) {
    if (kind == _query) return ProgramIdlSearch.query(value);
    if (kind == _nestedInstruction) {
      final path = (jsonDecode(value) as List).cast<String>();
      return ProgramIdlSearch.entry(
        ProgramIdlCategory.instructions,
        ProgramIdlEntryId.fromInstructionPath(path),
      );
    }
    final category = ProgramIdlCategory.values.byName(kind);
    final id = category == ProgramIdlCategory.instructions
        ? ProgramIdlEntryId.fromInstructionPath([value])
        : ProgramIdlEntryId(value);
    return ProgramIdlSearch.entry(category, id);
  }
}
