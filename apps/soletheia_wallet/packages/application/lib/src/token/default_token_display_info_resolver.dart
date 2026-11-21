import '../network/cluster.dart';
import 'mint_account.dart';
import 'mint_account_address.dart';
import 'token_display_info.dart';
import 'token_display_info_resolver.dart';
import 'token_image_uri.dart';
import 'token_metadata_uri.dart';
import 'token_name.dart';
import 'token_offchain_metadata.dart';
import 'token_offchain_metadata_reader.dart';
import 'token_offchain_metadata_reader_exception.dart';
import 'token_registry.dart';
import 'token_registry_exception.dart';
import 'token_symbol.dart';

class DefaultTokenDisplayInfoResolver implements TokenDisplayInfoResolver {
  const DefaultTokenDisplayInfoResolver(this.registry, this.offchainReader);

  final TokenRegistry registry;
  final TokenOffchainMetadataReader offchainReader;
  static const _maxConcurrentReads = 8;

  @override
  Future<Map<MintAccountAddress, TokenDisplayInfo>> resolveMany(
    Cluster cluster,
    Iterable<MintAccount> mints,
  ) async {
    final byAddress = {for (final mint in mints) mint.address: mint};
    final uris = {for (final mint in byAddress.values) ?mint.metadata?.uri}
        .toList();
    final offchain = <TokenMetadataUri, TokenOffchainMetadata>{};
    for (var start = 0; start < uris.length; start += _maxConcurrentReads) {
      await Future.wait(
        uris.skip(start).take(_maxConcurrentReads).map((uri) async {
          try {
            offchain[uri] = await offchainReader.read(uri);
          } on TokenOffchainMetadataReaderException {
            // Leave this URI unresolved so its mints can use the registry.
          }
        }),
      );
    }

    final result = <MintAccountAddress, TokenDisplayInfo>{};
    final missing = <MintAccountAddress>{};
    for (final mint in byAddress.values) {
      final metadata = mint.metadata;
      final extra = offchain[metadata?.uri];
      final info = TokenDisplayInfo(
        name: _name(metadata?.name) ?? _name(extra?.name),
        symbol: _symbol(metadata?.symbol) ?? _symbol(extra?.symbol),
        logoUri: _logo(extra?.image),
      );
      result[mint.address] = info;
      if (info.name == null || info.symbol == null || info.logoUri == null) {
        missing.add(mint.address);
      }
    }

    if (missing.isNotEmpty) {
      try {
        final entries = await registry.lookupMany(cluster, missing);
        for (final address in missing) {
          final entry = entries[address];
          if (entry == null) continue;
          final info = result[address]!;
          result[address] = TokenDisplayInfo(
            name: info.name ?? _name(entry.name),
            symbol: info.symbol ?? _symbol(entry.symbol),
            logoUri: info.logoUri ?? _logo(entry.logoUri),
          );
        }
      } on TokenRegistryException {
        // The on-chain and off-chain values remain usable.
      }
    }
    return Map.unmodifiable(result);
  }

  TokenName? _name(TokenName? name) {
    return name == null || name.value.trim().isEmpty ? null : name;
  }

  TokenSymbol? _symbol(TokenSymbol? symbol) {
    return symbol == null || symbol.value.trim().isEmpty ? null : symbol;
  }

  TokenImageUri? _logo(TokenImageUri? logo) {
    final uri = logo?.value;
    if (uri == null ||
        !uri.isScheme('http') && !uri.isScheme('https') ||
        uri.host.isEmpty) {
      return null;
    }
    return logo;
  }
}
