import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/utl.dart';
import 'package:test/test.dart';

void main() {
  MintAccountAddress mint(int index) {
    return MintAccountAddress(AccountAddress(Uint8List(32)..last = index));
  }

  final first = mint(1);
  final second = mint(2);
  final missing = mint(3);
  final logoUri = Uri.parse('https://example.org/usdc.webp');

  for (final (cluster, chainId) in [
    (Cluster.mainnet, 101),
    (Cluster.testnet, 102),
    (Cluster.devnet, 103),
  ]) {
    test('looks up multiple mints by address on ${cluster.name}', () async {
      var requests = 0;
      final registry = UtlTokenRegistry(
        MockClient((request) async {
          requests++;
          expect(request.method, 'POST');
          expect(
            request.url,
            Uri.parse(
              'https://token-list-api.solana.cloud/v1/mints?chainId=$chainId',
            ),
          );
          final firstAddress = base58.encode(first.value.bytes);
          final secondAddress = base58.encode(second.value.bytes);
          final missingAddress = base58.encode(missing.value.bytes);
          expect(jsonDecode(request.body), {
            'addresses': unorderedEquals([
              firstAddress,
              secondAddress,
              missingAddress,
            ]),
          });
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'chainId': chainId,
                  'address': secondAddress,
                  'name': 'GMT',
                  'symbol': 'GMT',
                },
                {
                  'chainId': chainId,
                  'address': firstAddress,
                  'name': 'USD Coin',
                  'symbol': 'USDC',
                  'logoURI': logoUri.toString(),
                },
                {
                  'chainId': chainId == 101 ? 102 : 101,
                  'address': missingAddress,
                  'name': 'Other cluster',
                  'symbol': 'X',
                },
                {
                  'chainId': chainId,
                  'address': base58.encode(mint(4).value.bytes),
                  'name': 'Unrequested',
                  'symbol': 'Y',
                },
              ],
            }),
            200,
          );
        }),
      );
      final entries = await registry.lookupMany(cluster, {
        first,
        second,
        missing,
      });
      expect(entries, {
        first: TokenRegistryEntry(
          name: const TokenName('USD Coin'),
          symbol: const TokenSymbol('USDC'),
          logoUri: TokenImageUri(logoUri),
        ),
        second: const TokenRegistryEntry(
          name: TokenName('GMT'),
          symbol: TokenSymbol('GMT'),
        ),
      });
      expect(requests, 1);
    });
  }

  test('skips empty input and splits large lookups into batches', () async {
    final batches = <List<String>>[];
    final registry = UtlTokenRegistry(
      MockClient((request) async {
        final addresses = List<String>.from(
          jsonDecode(request.body)['addresses'] as List,
        );
        batches.add(addresses);
        return http.Response(
          jsonEncode({
            'content': [
              for (final address in addresses)
                {
                  'chainId': 101,
                  'address': address,
                  'name': 'Test',
                  'symbol': 'T',
                  'logoURI': null,
                },
            ],
          }),
          200,
        );
      }),
    );
    expect(await registry.lookupMany(Cluster.mainnet, {}), isEmpty);
    expect(batches, isEmpty);
    final mints = {for (var i = 0; i < 101; i++) mint(i)};
    final entries = await registry.lookupMany(Cluster.mainnet, mints);
    expect(entries.keys, unorderedEquals(mints));
    expect(batches.map((batch) => batch.length), [100, 1]);
  });

  test('distinguishes transport failures and malformed replies from unlisted mints', () async {
    final responses = [
      http.Response('', 503),
      http.Response('invalid JSON', 200),
      http.Response('{"content":{}}', 200),
      http.Response(
        jsonEncode({
          'content': [
            {
              'chainId': 101,
              'address': base58.encode(first.value.bytes),
              'symbol': 'T',
            },
          ],
        }),
        200,
      ),
      http.Response('{"content":[]}', 200),
    ].iterator;
    final registry = UtlTokenRegistry(
      MockClient((_) async {
        responses.moveNext();
        return responses.current;
      }),
    );
    Future<Map<MintAccountAddress, TokenRegistryEntry>> lookup() {
      return registry.lookupMany(Cluster.mainnet, {first});
    }

    await expectLater(lookup(), throwsA(isA<TokenRegistryLookupFailed>()));
    for (var i = 0; i < 3; i++) {
      await expectLater(lookup(), throwsA(isA<InvalidTokenRegistryResponse>()));
    }
    expect(await lookup(), isEmpty);
  });

  test('reports a timed out request as a lookup failure', () async {
    final registry = UtlTokenRegistry(
      MockClient((_) => Completer<http.Response>().future),
      config: UtlTokenRegistryConfig(timeout: Duration.zero),
    );
    await expectLater(
      registry.lookupMany(Cluster.mainnet, {first}),
      throwsA(
        isA<TokenRegistryLookupFailed>().having(
          (e) => e.cause,
          'cause',
          isA<TimeoutException>(),
        ),
      ),
    );
  });
}
