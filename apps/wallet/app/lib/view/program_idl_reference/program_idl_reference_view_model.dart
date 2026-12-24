import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'program_idl_reference_view_model.g.dart';

@riverpod
class ProgramIdlReferenceViewModel extends _$ProgramIdlReferenceViewModel {
  @override
  String build(String programId) => '';

  void search(String text) => state = text;
}
