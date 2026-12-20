import 'dart:async';
import 'dart:convert';

import 'package:application/inscription.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/token.dart';

import '../support/test_cluster_selection_store.dart';
import '../support/test_json_deserializer.dart';

void main() {
  test('uses the selected RPC for inscription artwork and reloads it on endpoint changes', () async {
    final endpoints = StreamController<Map<Cluster, RpcEndpoint>>();
    addTearDown(endpoints.close);
    final calls = <Uri>[];
    final container = ProviderContainer.test(
      overrides: [
        clusterSelectionStoreProvider.overrideWithValue(
          TestClusterSelectionStore()..cluster = Cluster.devnet,
        ),
        rpcEndpointsProvider.overrideWith((ref) => endpoints.stream),
        jsonRpcClientProvider.overrideWith((ref) {
          final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
          final client = MockClient((request) async {
            calls.add(request.url);
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['method'], 'getMultipleAccounts');
            return http.Response(
              jsonEncode({
                'jsonrpc': '2.0',
                'id': body['id'],
                'result': {
                  'context': {'slot': 100},
                  'value': [
                    {
                      'lamports': 1,
                      'executable': false,
                      'owner': '1NSCRfGeyo7wPUazGbaPBUsTM49e1k2aXewHGARfzSo',
                      'data': [
                        base64Encode([calls.length]),
                        'base64',
                      ],
                    },
                  ],
                },
              }),
              200,
            );
          });
          ref.onDispose(client.close);
          return JsonRpcClient(
            endpoint.value,
            deserializer: const TestJsonDeserializer(),
            client: client,
          );
        }),
      ],
    );
    final external = TokenImageUri(Uri.https('example.org', '/ordinary.png'));
    expect(
      await container
          .listen(tokenImageProvider(external).future, (_, _) {})
          .read(),
      isA<NetworkImage>(),
    );
    expect(calls, isEmpty);
    final uri = TokenImageUri(
      Uri.https(
        'igw.metaplex.com',
        '/devnet/bkJLHtSgWVjAvNH2QxESfUpH5sUozgeDPhht8DnCD3b',
      ),
    );
    final image = container.listen(tokenImageProvider(uri).future, (_, _) {});
    final pending = image.read();
    final first = RpcEndpoint(Uri.https('rpc-a.example'));
    endpoints.add({Cluster.devnet: first});
    expect(((await pending) as MemoryImage).bytes, [1]);
    final second = RpcEndpoint(Uri.https('rpc-b.example'));
    // The cluster check must still run when the endpoint stays the same.
    endpoints.add({Cluster.devnet: second, Cluster.mainnet: second});
    await Future<void>.delayed(Duration.zero);
    expect(((await image.read()) as MemoryImage).bytes, [2]);
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.mainnet);
    await expectLater(image.read(), throwsA(isA<InscriptionClusterMismatch>()));
    final metadata = container.read(tokenOffchainMetadataReaderProvider);
    await expectLater(
      metadata.read(TokenMetadataUri.tryParse(uri.value.toString())!),
      throwsA(isA<TokenOffchainMetadataReadFailed>()),
    );
    expect(calls, [first.value, second.value]);

    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    expect(((await image.read()) as MemoryImage).bytes, [3]);
    expect(calls, [first.value, second.value, second.value]);
  });
}
