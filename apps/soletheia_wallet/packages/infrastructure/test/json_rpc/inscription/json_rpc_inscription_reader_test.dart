import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/inscription.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/http.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const address = '5qbg8ACDT7xgLuMXUkXoiKU1u2KyLwMU81qPHNUsSmL4';
  const logo = 'bkJLHtSgWVjAvNH2QxESfUpH5sUozgeDPhht8DnCD3b';
  const owner = '1NSCRfGeyo7wPUazGbaPBUsTM49e1k2aXewHGARfzSo';
  final endpoint = Uri.https('custom-rpc.test', '/solana');
  final uri = Uri.https('igw.metaplex.com', '/devnet/$address');
  final accountAddress = AccountAddress.fromBase58(address);
  late InscriptionReader reader;
  late http.Client externalClient;
  late List<String> requests;
  late List<Uri> httpRequests;
  Map<String, Object?>? account;
  late List<List<String>> batches;

  setUp(() {
    requests = [];
    batches = [];
    httpRequests = [];
    final rpc = JsonRpcClient(
      endpoint,
      deserializer: const RustJsonDeserializer(),
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url, endpoint);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final params = body['params'] as List;
        expect(body['method'], 'getMultipleAccounts');
        expect(params.last, {
          'encoding': 'base64',
          'commitment': 'confirmed',
          'minContextSlot': 0,
        });
        final keys = (params.first as List).cast<String>();
        batches.add(keys);
        requests.addAll(keys);
        return http.Response(
          jsonEncode({
            'jsonrpc': '2.0',
            'id': body['id'],
            'result': {
              'context': {'slot': 100},
              'value': [
                for (final _ in keys)
                  if (account case final value?)
                    {'lamports': 1, 'executable': false, ...value}
                  else
                    null,
              ],
            },
          }),
          200,
        );
      }),
    );
    reader = JsonRpcInscriptionReader(rpc);
    externalClient = MockClient((request) async {
      httpRequests.add(request.url);
      return http.Response('ordinary HTTP', 200);
    });
    addTearDown(externalClient.close);
  });

  test(
    'combines concurrent inscription reads and deduplicates addresses',
    () async {
      account = {
        'owner': owner,
        'data': ['AQ==', 'base64'],
      };
      final results = await Future.wait([
        reader.read(accountAddress),
        reader.read(AccountAddress.fromBase58(logo)),
        reader.read(accountAddress),
      ]);
      expect(batches, [
        [address, logo],
      ]);
      expect(results.map((data) => data.bytes.single), [1, 1, 1]);
    },
  );

  test('resolves a relative logo in inscription JSON and reads both from the configured RPC', () async {
    const document = '{ "image": "$logo", "custom": 1.00 }\n';
    account = {
      'owner': owner,
      'data': [
        base64Encode(utf8.encode(document)),
        'base64',
      ],
    };
    final metadata = await HttpTokenOffchainMetadataReader(
      externalClient,
      cluster: Cluster.devnet,
      inscriptionReader: reader,
    ).read(TokenMetadataUri.tryParse(uri.toString())!);
    expect(metadata.json.value, document);
    account = {
      'owner': owner,
      'data': [
        base64Encode([137, 80, 78, 71]),
        'base64',
      ],
    };
    final imageReference = InscriptionReference.fromUri(
      metadata.image!.value,
      expectedCluster: Cluster.devnet,
    );
    final image = await reader.read(imageReference.address);
    expect(image.bytes, [137, 80, 78, 71]);
    expect(requests, [address, logo]);
    expect(httpRequests, isEmpty);
  });

  test(
    'rejects a missing or foreign-owned account without contacting the gateway',
    () async {
      for (final value in [
        null,
        {
          'owner': address,
          'data': ['AQ==', 'base64'],
        },
      ]) {
        account = value;
        await expectLater(
          reader.read(accountAddress),
          throwsA(isA<InscriptionAccountUnavailable>()),
        );
      }
      expect(httpRequests, isEmpty);
    },
  );

  test(
    'rejects Devnet metadata on Mainnet without requesting RPC or HTTP',
    () async {
      final metadataReader = HttpTokenOffchainMetadataReader(
        externalClient,
        cluster: Cluster.mainnet,
        inscriptionReader: reader,
      );
      await expectLater(
        metadataReader.read(TokenMetadataUri.tryParse(uri.toString())!),
        throwsA(isA<TokenOffchainMetadataReadFailed>()),
      );
      expect(requests, isEmpty);
      expect(httpRequests, isEmpty);
    },
  );

  test(
    'rejects malformed gateway URLs without requesting RPC or HTTP',
    () async {
      final metadataReader = HttpTokenOffchainMetadataReader(
        externalClient,
        cluster: Cluster.devnet,
        inscriptionReader: reader,
      );
      final malformed = TokenMetadataUri.tryParse(
        uri.replace(path: '/devnet/123').toString(),
      )!;
      await expectLater(
        metadataReader.read(malformed),
        throwsA(isA<TokenOffchainMetadataReadFailed>()),
      );
      expect(requests, isEmpty);
      expect(httpRequests, isEmpty);
    },
  );

  test('maps invalid RPC data to the reader exception', () async {
    account = {
      'owner': owner,
      'data': ['invalid!', 'base64'],
    };
    await expectLater(
      reader.read(accountAddress),
      throwsA(isA<InscriptionReadFailed>()),
    );
  });

  test('maps inscription failures to the metadata reader contract and retries through RPC only', () async {
    final metadataReader = HttpTokenOffchainMetadataReader(
      externalClient,
      cluster: Cluster.devnet,
      inscriptionReader: reader,
    );
    final metadataUri = TokenMetadataUri.tryParse(uri.toString())!;
    account = null;
    await expectLater(
      metadataReader.read(metadataUri),
      throwsA(isA<TokenOffchainMetadataReadFailed>()),
    );
    account = {
      'owner': owner,
      'data': [base64Encode(utf8.encode('{"name":"test"}')), 'base64'],
    };
    expect(
      (await metadataReader.read(metadataUri)).name,
      const TokenName('test'),
    );
    expect(requests, [address, address]);
    expect(httpRequests, isEmpty);
  });
}
