import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/inscription.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:http/http.dart' as http;

class HttpTokenOffchainMetadataReader implements TokenOffchainMetadataReader {
  HttpTokenOffchainMetadataReader(
    this._client, {
    required this.cluster,
    required this.inscriptionReader,
  });

  final Cluster cluster;
  final FutureOr<InscriptionReader> inscriptionReader;

  final http.Client _client;
  final _cache = <Uri, TokenOffchainMetadata>{};
  final _pending = <Uri, Future<TokenOffchainMetadata>>{};
  static const _capacity = 128;
  static const _timeout = Duration(seconds: 10);

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    final key = uri.value;
    final cached = _cache.remove(key);
    if (cached != null) {
      _cache[key] = cached;
      return cached;
    }
    return _pending.putIfAbsent(key, () async {
      try {
        final metadata = await _fetch(key);
        if (_cache.length >= _capacity) _cache.remove(_cache.keys.first);
        _cache[key] = metadata;
        return metadata;
      } finally {
        _pending.remove(key);
      }
    });
  }

  Future<TokenOffchainMetadata> _fetch(Uri uri) async {
    final Uint8List bytes;
    try {
      bytes = InscriptionReference.recognizes(uri)
          ? await _readInscription(uri).timeout(_timeout)
          : await _readHttp(uri);
    } on http.ClientException {
      throw const TokenOffchainMetadataReadFailed();
    } on TimeoutException {
      throw const TokenOffchainMetadataReadFailed();
    }
    try {
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final image = _uri(json['image'], uri);
      final animation = _uri(json['animation_url'], uri);
      final external = _uri(json['external_url'], uri);
      final description = json['description'] as String?;
      return TokenOffchainMetadata(
        name: json['name'] == null ? null : TokenName(json['name'] as String),
        symbol: json['symbol'] == null
            ? null
            : TokenSymbol(json['symbol'] as String),
        description: description == null ? null : TokenDescription(description),
        image: image == null ? null : TokenImageUri(image),
        externalUrl: external == null ? null : TokenExternalUri(external),
        animationUrl: animation == null ? null : TokenAnimationUri(animation),
        attributes: [
          for (final attribute in json['attributes'] as List? ?? [])
            TokenMetadataAttribute(
              traitType: TokenTraitType(
                (attribute as Map<String, dynamic>)['trait_type'] as String,
              ),
              value: TokenTraitValue(attribute['value'] as String),
            ),
        ],
        properties: _properties(
          json['properties'] as Map<String, dynamic>?,
          uri,
        ),
      );
    } on TypeError {
      throw const InvalidTokenOffchainMetadata();
    } on FormatException {
      throw const InvalidTokenOffchainMetadata();
    }
  }

  Future<Uint8List> _readInscription(Uri uri) async {
    try {
      final reference = InscriptionReference.fromUri(
        uri,
        expectedCluster: cluster,
      );
      final reader = await inscriptionReader;
      final data = await reader.read(reference.address);
      return data.bytes;
    } on Exception {
      throw const TokenOffchainMetadataReadFailed();
    }
  }

  Future<Uint8List> _readHttp(Uri uri) async {
    if (!{'http', 'https'}.contains(uri.scheme) || uri.host.isEmpty) {
      throw const TokenOffchainMetadataReadFailed();
    }
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw const TokenOffchainMetadataReadFailed();
    }
    return response.bodyBytes;
  }

  static Uri? _uri(Object? value, Uri base) {
    if (value == null || value == '') return null;
    return base.resolve(value as String);
  }

  static TokenMetadataProperties? _properties(
    Map<String, dynamic>? json,
    Uri base,
  ) {
    if (json == null) return null;
    final category = json['category'] as String?;
    return TokenMetadataProperties(
      category: category == null ? null : TokenMediaCategory(category),
      files: [
        for (final file in json['files'] as List? ?? [])
          TokenMetadataFile(
            uri: TokenFileUri(
              _uri((file as Map<String, dynamic>)['uri'], base) ??
                  (throw const FormatException()),
            ),
            type: TokenFileMimeType(file['type'] as String),
            cdn: file['cdn'] as bool?,
          ),
      ],
    );
  }
}
