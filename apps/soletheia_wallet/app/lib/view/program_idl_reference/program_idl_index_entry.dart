import 'package:application/program.dart';

import '../../program.dart';

class ProgramIdlIndexEntry {
  const ProgramIdlIndexEntry(this.name, this.docs, {this.code, this.message});

  final String name;
  final List<String> docs;
  final int? code;
  final String? message;

  String get id => code?.toString() ?? name;

  bool matches(String query) {
    return query.isEmpty ||
        name.toLowerCase().contains(query) ||
        (code?.toString().contains(query) ?? false) ||
        (message?.toLowerCase().contains(query) ?? false) ||
        docs.any((line) => line.toLowerCase().contains(query));
  }

  static Iterable<ProgramIdlIndexEntry> entries(
    ProgramIdl idl,
    ProgramIdlCategory category,
  ) {
    return switch (category) {
      ProgramIdlCategory.instructions => idl.allInstructions.map(
        (item) => ProgramIdlIndexEntry(item.name, item.docs),
      ),
      ProgramIdlCategory.accounts => idl.accounts.map(
        (item) => ProgramIdlIndexEntry(item.name, item.docs),
      ),
      ProgramIdlCategory.types => idl.types.map(
        (item) => ProgramIdlIndexEntry(item.name, item.docs),
      ),
      ProgramIdlCategory.events => idl.events.map(
        (item) => ProgramIdlIndexEntry(item.name, item.docs),
      ),
      ProgramIdlCategory.errors => idl.errors.map(
        (item) => ProgramIdlIndexEntry(
          item.name,
          item.docs,
          code: item.code,
          message: item.msg,
        ),
      ),
    };
  }
}
