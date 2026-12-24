import 'package:application/token.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/http.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../inscription.dart';
import '../network/current_cluster.dart';

part 'token_offchain_metadata_reader.g.dart';

@riverpod
TokenOffchainMetadataReader tokenOffchainMetadataReader(Ref ref) {
  final cluster = ref.watch(currentClusterProvider).requireValue;
  final client = http.Client();
  ref.onDispose(client.close);
  return HttpTokenOffchainMetadataReader(
    client,
    cluster: cluster,
    inscriptionReader: ref.watch(inscriptionReaderProvider),
  );
}
