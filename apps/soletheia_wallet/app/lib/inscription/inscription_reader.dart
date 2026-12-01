import 'package:application/inscription.dart';
import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';
import '../network/rpc_endpoints.dart';

part 'inscription_reader.g.dart';

@riverpod
FutureOr<InscriptionReader> inscriptionReader(Ref ref, Cluster cluster) {
  final endpoint = ref
      .watch(
        rpcEndpointsProvider.select(
          (endpoints) => endpoints.whenData(
            (urls) => urls[cluster] ?? cluster.defaultEndpoint,
          ),
        ),
      )
      .requireValue;
  return JsonRpcInscriptionReader(ref.watch(jsonRpcClientProvider(endpoint)));
}
