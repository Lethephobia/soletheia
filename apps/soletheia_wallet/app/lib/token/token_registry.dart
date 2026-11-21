import 'package:application/token.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/utl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'token_registry.g.dart';

@riverpod
TokenRegistry tokenRegistry(Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return UtlTokenRegistry(client);
}
