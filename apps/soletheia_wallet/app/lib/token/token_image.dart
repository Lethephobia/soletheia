import 'package:application/inscription.dart';
import 'package:application/token.dart';
import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../inscription.dart';
import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import '../retry/retry_read.dart';

part 'token_image.g.dart';

@Riverpod(retry: retryRead)
FutureOr<ImageProvider> tokenImage(Ref ref, TokenImageUri uri) {
  if (!InscriptionReference.recognizes(uri.value)) {
    return NetworkImage(uri.value.toString());
  }
  final cluster = ref.watch(currentClusterProvider).requireValue;
  final reference = InscriptionReference.fromUri(
    uri.value,
    expectedCluster: cluster,
  );
  ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(inscriptionReaderProvider);
  return reader.read(reference.address).then((data) => MemoryImage(data.bytes));
}
