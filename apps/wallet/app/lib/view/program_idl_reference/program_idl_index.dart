import 'package:application/program.dart';

final class ProgramIdlIndex {
  ProgramIdlIndex(this.idl);

  final ProgramIdl idl;
  late final _typeDocs = {for (final type in idl.types) type.name: type.docs};

  List<String> _docs(ProgramIdlEntry entry) {
    if (entry.docs.isNotEmpty) return entry.docs;
    // Anchor can store account and event documentation on the matching type.
    return switch (entry) {
      IdlAccountEntry(value: AnchorIdlAccountDefinition()) ||
      IdlEventEntry(
        value: AnchorIdlEvent(),
      ) => _typeDocs[entry.name] ?? const [],
      _ => const [],
    };
  }

  String? description(ProgramIdlEntry entry) {
    final message = entry is IdlErrorEntry ? entry.value.msg?.trim() : null;
    final text = message != null && message.isNotEmpty
        ? message
        : _docs(entry).join(' ').trim();
    return text.isEmpty ? null : text.replaceAll(RegExp(r'\s+'), ' ');
  }

  bool matches(ProgramIdlEntry entry, String query) {
    if (query.isEmpty || entry.name.toLowerCase().contains(query)) return true;
    if (entry case IdlErrorEntry(value: final error)) {
      if (error.code.toString().contains(query) ||
          (error.msg?.toLowerCase().contains(query) ?? false)) {
        return true;
      }
    }
    return _docs(entry).any((line) => line.toLowerCase().contains(query));
  }

  // The full search still includes every documentation and error match.
  List<ProgramIdlEntry> suggestions(
    ProgramIdlCategory category,
    String query,
  ) {
    const limit = 4;
    final exact = <ProgramIdlEntry>[];
    final prefixes = <ProgramIdlEntry>[];
    final names = <ProgramIdlEntry>[];
    final other = <ProgramIdlEntry>[];
    for (final entry in idl.entries(category)) {
      final name = entry.name.toLowerCase();
      if (name == query ||
          (entry is IdlErrorEntry && entry.value.code.toString() == query)) {
        exact.add(entry);
      } else if (name.startsWith(query)) {
        prefixes.add(entry);
      } else if (name.contains(query)) {
        names.add(entry);
      } else if (other.length < limit && matches(entry, query)) {
        other.add(entry);
      }
    }
    return exact
        .followedBy(prefixes)
        .followedBy(names)
        .followedBy(other)
        .take(limit)
        .toList();
  }
}
