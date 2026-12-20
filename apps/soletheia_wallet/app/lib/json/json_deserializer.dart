import 'package:application/json.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'json_deserializer.g.dart';

@riverpod
JsonDeserializer jsonDeserializer(Ref ref) {
  return const RustJsonDeserializer();
}
