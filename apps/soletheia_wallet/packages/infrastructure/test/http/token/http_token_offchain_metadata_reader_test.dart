import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/inscription.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/http.dart';
import 'package:test/test.dart';

class _NoInscriptions implements InscriptionReader {
  const _NoInscriptions();

  @override
  Future<InscriptionData> read(AccountAddress address) {
    throw StateError('Unexpected inscription read');
  }
}

void main() {
  final uri = TokenMetadataUri.tryParse('https://example.org/asset/meta.json')!;
  test(
    'reads the standard fields and shares requests for the same URI',
    () async {
      final document = jsonEncode({
        'publisher_field': [true, 4],
        'name': 'Coin',
        'symbol': 'C',
        'description': 'Demo',
        'image': 'logo.png',
        'external_url': 'https://example.org',
        'animation_url': 'movie.mp4',
        'attributes': [
          {'trait_type': 'Category', 'value': 'Utility'},
        ],
        'properties': {
          'category': 'video',
          'files': [
            {'uri': 'movie.mp4', 'type': 'video/mp4', 'cdn': true},
          ],
        },
      });
      var count = 0;
      final reader = HttpTokenOffchainMetadataReader(
        MockClient((request) async {
          count++;
          expect(request.url, uri.value);
          return http.Response(
            document,
            200,
          );
        }),
        cluster: Cluster.devnet,
        inscriptionReader: const _NoInscriptions(),
      );
      final metadata = (await Future.wait([reader.read(uri), reader.read(uri)]))
          .first;
      expect(
        metadata,
        TokenOffchainMetadata(
          json: TokenMetadataJson(document),
          name: const TokenName('Coin'),
          symbol: const TokenSymbol('C'),
          description: const TokenDescription('Demo'),
          image: TokenImageUri(uri.value.resolve('logo.png')),
          externalUrl: TokenExternalUri(Uri.parse('https://example.org')),
          animationUrl: TokenAnimationUri(uri.value.resolve('movie.mp4')),
          attributes: const [
            TokenMetadataAttribute(
              traitType: TokenTraitType('Category'),
              value: TokenTraitValue('Utility'),
            ),
          ],
          properties: TokenMetadataProperties(
            category: const TokenMediaCategory('video'),
            files: [
              TokenMetadataFile(
                uri: TokenFileUri(uri.value.resolve('movie.mp4')),
                type: const TokenFileMimeType('video/mp4'),
                cdn: true,
              ),
            ],
          ),
        ),
      );
      expect(await reader.read(uri), metadata);
      expect(count, 1);
    },
  );
  test(
    'reads publisher links, falls back per field and keeps numeric traits',
    () async {
      final reader = HttpTokenOffchainMetadataReader(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'external_url': 'javascript:alert(1)',
              'website': 'https://project.example',
              'twitter': '@project',
              'extensions': {
                'twitter': 'https://x.com/project',
                'website': 'https://other.example',
                'discord': 123,
                'telegram': 'https://t.me/project',
                'tgann': 'https://t.me/project_news',
                'tggroup': 'https://t.me/project_chat',
              },
              'links': {
                'discord': 'https://discord.gg/project',
                'github': 'file:///tmp/example',
              },
              'attributes': [
                {'trait_type': 'Level', 'value': 12},
                {'trait_type': 'Broken'},
              ],
              'properties': {
                'files': [
                  {'type': 'image/png'},
                ],
              },
            }),
            200,
          ),
        ),
        cluster: Cluster.devnet,
        inscriptionReader: const _NoInscriptions(),
      );
      final metadata = await reader.read(uri);
      expect(metadata.externalUrl, isNull);
      expect(
        metadata.extensions,
        TokenOffchainMetadataExtensions(
          website: TokenExternalUri(Uri.https('other.example')),
          twitter: TokenExternalUri(Uri.https('x.com', '/project')),
          discord: TokenExternalUri(Uri.https('discord.gg', '/project')),
          telegram: TokenExternalUri(Uri.https('t.me', '/project')),
          tgann: TokenExternalUri(Uri.https('t.me', '/project_news')),
          tggroup: TokenExternalUri(Uri.https('t.me', '/project_chat')),
        ),
      );
      expect(metadata.attributes.single.value.value, '12');
      expect(metadata.properties?.files, isEmpty);
    },
  );

  test('retries failures and accepts metadata without an image', () async {
    final responses = [
      http.Response('', 503),
      http.Response('[]', 200),
      http.Response('{"description":"Demo"}', 200),
    ].iterator;
    final reader = HttpTokenOffchainMetadataReader(
      MockClient((_) async {
        responses.moveNext();
        return responses.current;
      }),
      cluster: Cluster.devnet,
      inscriptionReader: const _NoInscriptions(),
    );
    await expectLater(
      reader.read(uri),
      throwsA(isA<TokenOffchainMetadataReadFailed>()),
    );
    await expectLater(
      reader.read(uri),
      throwsA(isA<InvalidTokenOffchainMetadata>()),
    );
    expect(
      await reader.read(uri),
      const TokenOffchainMetadata(
        json: TokenMetadataJson('{"description":"Demo"}'),
        description: TokenDescription('Demo'),
      ),
    );
  });
}
