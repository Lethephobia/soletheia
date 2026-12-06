import 'dart:convert';
import 'dart:isolate';

import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'program_idl_json_view_model.g.dart';

@riverpod
Future<List<String>> programIdlJsonViewModel(Ref ref, ProgramIdlJson document) {
  return Isolate.run(() => const LineSplitter().convert(document.format()));
}
