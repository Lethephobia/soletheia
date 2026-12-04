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
      final source = utf8.decode(bytes);
      final json = jsonDecode(source) as Map<String, dynamic>;
      final image = _uri(json['image'], uri);
      final animation = _uri(json['animation_url'], uri);
      final externalUrl = json['external_url'];
      return TokenOffchainMetadata(
        json: TokenMetadataJson(source),
        name: switch (json['name']) {
          final String name => TokenName(name),
          _ => null,
        },
        symbol: switch (json['symbol']) {
          final String symbol => TokenSymbol(symbol),
          _ => null,
        },
        description: switch (json['description']) {
          final String text => TokenDescription(text),
          _ => null,
        },
        image: image == null ? null : TokenImageUri(image),
        externalUrl: externalUrl is String
            ? TokenExternalUri.tryParse(externalUrl, base: uri)
            : null,
        extensions: _extensions(json),
        animationUrl: animation == null ? null : TokenAnimationUri(animation),
        attributes: [
          if (json['attributes'] case final List<Object?> attributes)
            for (final attribute in attributes)
              if (attribute
                  case {
                    'trait_type': final String name,
                    'value': final Object value,
                  }
                  when value is String || value is num || value is bool)
                TokenMetadataAttribute(
                  traitType: TokenTraitType(name),
                  value: TokenTraitValue(value.toString()),
                ),
        ],
        properties: switch (json['properties']) {
          final Map<String, dynamic> properties => _properties(properties, uri),
          _ => null,
        },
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
    if (value is! String || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    return uri == null ? null : base.resolveUri(uri);
  }

  static TokenOffchainMetadataExtensions? _extensions(
    Map<String, dynamic> json,
  ) {
    final sources = [
      if (json['extensions'] case final Map<String, dynamic> extensions)
        extensions,
      json,
      if (json['links'] case final Map<String, dynamic> links) links,
    ];
    final extensions = TokenOffchainMetadataExtensions(
      website: _projectLink(sources, const ['website']),
      twitter: _projectLink(sources, const ['twitter', 'x']),
      telegram: _projectLink(sources, const ['telegram']),
      tgann: _projectLink(sources, const ['tgann']),
      tggroup: _projectLink(sources, const ['tggroup']),
      discord: _projectLink(sources, const ['discord']),
      github: _projectLink(sources, const ['github']),
    );
    return extensions == const TokenOffchainMetadataExtensions()
        ? null
        : extensions;
  }

  static TokenExternalUri? _projectLink(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      for (final key in keys) {
        if (source[key] case final String text) {
          final link = TokenExternalUri.tryParse(text);
          if (link != null) return link;
        }
      }
    }
    return null;
  }

  static TokenMetadataProperties _properties(
    Map<String, dynamic> json,
    Uri base,
  ) {
    return TokenMetadataProperties(
      category: switch (json['category']) {
        final String text => TokenMediaCategory(text),
        _ => null,
      },
      files: [
        if (json['files'] case final List<Object?> files)
          for (final file in files)
            if (file case {'uri': final String text, 'type': final String type})
              if (_uri(text, base) case final uri?)
                TokenMetadataFile(
                  uri: TokenFileUri(uri),
                  type: TokenFileMimeType(type),
                  cdn: switch (file['cdn']) {
                    final bool cdn => cdn,
                    _ => null,
                  },
                ),
      ],
    );
  }
}
