import 'dart:async';
import 'dart:convert';

import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';
import 'package:http/http.dart' as http;

import 'utl_token_registry_config.dart';

class UtlTokenRegistry implements TokenRegistry {
  UtlTokenRegistry(this._client, {UtlTokenRegistryConfig? config})
    : _config = config ?? UtlTokenRegistryConfig();

  static const _batchSize = 100;
  final http.Client _client;
  final UtlTokenRegistryConfig _config;

  @override
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  ) async {
    final chainId = switch (cluster) {
      Cluster.mainnet => 101,
      Cluster.testnet => 102,
      Cluster.devnet => 103,
    };
    final endpoint = _config.endpoint.replace(
      queryParameters: {
        ..._config.endpoint.queryParameters,
        'chainId': chainId.toString(),
      },
    );
    final entries = <MintAccountAddress, TokenRegistryEntry>{};
    for (final batch in mints.slices(_batchSize)) {
      final byAddress = {
        for (final mint in batch) base58.encode(mint.value.bytes): mint,
      };
      final rows = await _fetch(endpoint, byAddress.keys.toList());
      for (final row in rows) {
        if (row case {
          'chainId': final int id,
          'address': final String address,
        }) {
          final mint = byAddress[address];
          if (id == chainId && mint != null) {
            entries[mint] = _decodeEntry(row);
          }
        } else {
          throw const InvalidTokenRegistryResponse();
        }
      }
    }
    return Map.unmodifiable(entries);
  }

  Future<List<Object?>> _fetch(Uri endpoint, List<String> addresses) async {
    try {
      final response = await _client
          .post(
            endpoint,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'addresses': addresses}),
          )
          .timeout(_config.timeout);
      if (response.statusCode != 200) {
        throw http.ClientException(
          'UTL returned HTTP ${response.statusCode}',
          endpoint,
        );
      }
      if (jsonDecode(utf8.decode(response.bodyBytes)) case {
        'content': final List<Object?> rows,
      }) {
        return rows;
      }
      throw const InvalidTokenRegistryResponse();
    } on http.ClientException catch (error) {
      throw TokenRegistryLookupFailed(error);
    } on TimeoutException catch (error) {
      throw TokenRegistryLookupFailed(error);
    } on FormatException {
      throw const InvalidTokenRegistryResponse();
    }
  }

  TokenRegistryEntry _decodeEntry(Map<Object?, Object?> row) {
    if (row case {'name': final String name, 'symbol': final String symbol}) {
      final logo = row['logoURI'];
      final uri = logo is String ? Uri.tryParse(logo) : null;
      return TokenRegistryEntry(
        name: TokenName(name),
        symbol: TokenSymbol(symbol),
        logoUri: uri != null && uri.hasScheme ? TokenImageUri(uri) : null,
      );
    }
    throw const InvalidTokenRegistryResponse();
  }
}
