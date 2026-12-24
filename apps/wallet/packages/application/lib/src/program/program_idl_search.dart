import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_category.dart';
import 'program_idl_entry_id.dart';

part 'program_idl_search.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlSearch with _$ProgramIdlSearch {
  const factory ProgramIdlSearch.query(String text) = ProgramIdlSearchQuery;

  const factory ProgramIdlSearch.entry(
    ProgramIdlCategory category,
    ProgramIdlEntryId id,
  ) = ProgramIdlSearchEntry;
}
