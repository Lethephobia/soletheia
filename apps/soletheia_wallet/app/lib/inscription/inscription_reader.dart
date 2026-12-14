import 'package:application/inscription.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';

part 'inscription_reader.g.dart';

@riverpod
InscriptionReader inscriptionReader(Ref ref) {
  return JsonRpcInscriptionReader(ref.watch(jsonRpcClientProvider));
}
