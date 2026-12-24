import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

class _Registry implements TokenRegistry {
  final entries = <MintAccountAddress, TokenRegistryEntry>{};
  final requests = <(Cluster, Set<MintAccountAddress>)>[];
  TokenRegistryException? failure;

  @override
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  ) async {
    requests.add((cluster, Set.of(mints)));
    if (failure case final error?) throw error;
    return {for (final mint in mints) mint: ?entries[mint]};
  }
}

class _OffchainReader implements TokenOffchainMetadataReader {
  final documents = <TokenMetadataUri, TokenOffchainMetadata>{};
  final requests = <TokenMetadataUri>[];

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    requests.add(uri);
    return documents[uri] ?? (throw const TokenOffchainMetadataReadFailed());
  }
}

void main() {
  final uri = TokenMetadataUri.tryParse('https://example.org/token.json')!;
  final logo = TokenImageUri(Uri.parse('https://example.org/token.png'));
  final registryLogo = TokenImageUri(
    Uri.parse('https://example.org/registry.png'),
  );
  final registryEntry = TokenRegistryEntry(
    name: const TokenName('Listed'),
    symbol: const TokenSymbol('REG'),
    image: registryLogo,
  );
  late _Registry registry;
  late _OffchainReader offchain;
  late TokenDisplayInfoResolver resolver;

  setUp(() {
    registry = _Registry();
    offchain = _OffchainReader();
    resolver = DefaultTokenDisplayInfoResolver(registry, offchain);
  });

  MintAccount mint(int index, {TokenMetadata? metadata}) {
    return MintAccount(
      lamports: Lamports(BigInt.zero),
      data: AccountData(Uint8List(0)),
      address: MintAccountAddress(AccountAddress(Uint8List(32)..last = index)),
      program: TokenProgram.original,
      decimals: TokenDecimals(6),
      supply: TokenAmount(BigInt.zero),
      metadata: metadata,
    );
  }

  TokenMetadata metadata(String name, String symbol, [TokenMetadataUri? uri]) {
    return TokenMetadata(
      source: TokenMetadataSource.metaplex(
        address: AccountAddress(Uint8List(32)),
        owner: AccountAddress(Uint8List(32)..last = 1),
      ),
      name: TokenName(name),
      symbol: TokenSymbol(symbol),
      uri: uri,
    );
  }

  test('fills individual fields and batches only incomplete mints on the requested cluster', () async {
    final usdc = mint(1, metadata: metadata('USD Coin', 'USDC'));
    final gmt = mint(2);
    final fromJson = mint(3, metadata: metadata(' ', 'CHAIN', uri));
    final partial = mint(4, metadata: metadata('On-chain', '', uri));
    offchain.documents[uri] = TokenOffchainMetadata(
      json: TokenMetadataJson(
        '{"name":"From JSON","symbol":" ","image":"${logo.value}"}',
      ),
      name: const TokenName('From JSON'),
      symbol: const TokenSymbol(' '),
      image: logo,
    );
    registry.entries.addAll({
      usdc.address: registryEntry,
      gmt.address: TokenRegistryEntry(
        name: const TokenName('GMT'),
        symbol: const TokenSymbol('GMT'),
        image: registryLogo,
      ),
      partial.address: registryEntry,
    });

    final result = await resolver.resolveMany(Cluster.mainnet, [
      usdc,
      gmt,
      fromJson,
      partial,
      usdc,
    ]);
    expect(offchain.requests, [uri]);
    expect(registry.requests.single.$1, Cluster.mainnet);
    expect(registry.requests.single.$2, {
      usdc.address,
      gmt.address,
      partial.address,
    });
    expect(result, {
      usdc.address: TokenDisplayInfo(
        name: const TokenName('USD Coin'),
        symbol: const TokenSymbol('USDC'),
        image: registryLogo,
      ),
      gmt.address: TokenDisplayInfo(
        name: const TokenName('GMT'),
        symbol: const TokenSymbol('GMT'),
        image: registryLogo,
      ),
      fromJson.address: TokenDisplayInfo(
        name: const TokenName('From JSON'),
        symbol: const TokenSymbol('CHAIN'),
        image: logo,
      ),
      partial.address: TokenDisplayInfo(
        name: const TokenName('On-chain'),
        symbol: const TokenSymbol('REG'),
        image: logo,
      ),
    });
  });

  test('reads the logo from the JSON document even when additional metadata has an image key', () async {
    final token = mint(
      1,
      metadata: metadata('Example', 'EX', uri).copyWith(
        additionalMetadata: TokenAdditionalMetadata({
          'image': registryLogo.value.toString(),
        }),
      ),
    );
    offchain.documents[uri] = TokenOffchainMetadata(
      json: TokenMetadataJson('{"image":"${logo.value}"}'),
      image: logo,
    );
    final result = await resolver.resolveMany(Cluster.devnet, [token]);
    expect(result[token.address]?.image, logo);
    expect(registry.requests, isEmpty);
  });

  test('skips the registry when JSON completes the display info', () async {
    final token = mint(1, metadata: metadata('Chain', '', uri));
    offchain.documents[uri] = TokenOffchainMetadata(
      json: TokenMetadataJson(
        '{"name":"JSON","symbol":"JSON","image":"${logo.value}"}',
      ),
      name: const TokenName('JSON'),
      symbol: const TokenSymbol('JSON'),
      image: logo,
    );
    expect(await resolver.resolveMany(Cluster.devnet, [token]), {
      token.address: TokenDisplayInfo(
        name: const TokenName('Chain'),
        symbol: const TokenSymbol('JSON'),
        image: logo,
      ),
    });
    expect(registry.requests, isEmpty);
  });

  test('recovers from missing JSON and unusable logos per mint', () async {
    final unavailable = mint(1, metadata: metadata('Chain', 'C', uri));
    final otherUri = TokenMetadataUri.tryParse(
      'https://example.org/other.json',
    )!;
    final unsupported = mint(2, metadata: metadata('', 'C', otherUri));
    final unlisted = mint(3);
    offchain.documents[otherUri] = TokenOffchainMetadata(
      json: const TokenMetadataJson('{"name":"JSON","image":"ipfs://example"}'),
      name: const TokenName('JSON'),
      image: TokenImageUri(Uri.parse('ipfs://example')),
    );
    registry.entries.addAll({
      unavailable.address: registryEntry,
      unsupported.address: registryEntry,
    });
    final result = await resolver.resolveMany(Cluster.testnet, [
      unavailable,
      unsupported,
      unlisted,
    ]);
    expect(registry.requests.single.$1, Cluster.testnet);
    expect(result, {
      unavailable.address: TokenDisplayInfo(
        name: const TokenName('Chain'),
        symbol: const TokenSymbol('C'),
        image: registryLogo,
      ),
      unsupported.address: TokenDisplayInfo(
        name: const TokenName('JSON'),
        symbol: const TokenSymbol('C'),
        image: registryLogo,
      ),
      unlisted.address: const TokenDisplayInfo(),
    });
  });

  test('preserves partial results on registry failure and retries on a later resolution', () async {
    final token = mint(1, metadata: metadata(' ', 'Chain', uri));
    offchain.documents[uri] = const TokenOffchainMetadata(
      json: TokenMetadataJson('{"name":"JSON"}'),
      name: TokenName('JSON'),
    );
    registry.failure = const InvalidTokenRegistryResponse();
    expect(await resolver.resolveMany(Cluster.devnet, [token]), {
      token.address: const TokenDisplayInfo(
        name: TokenName('JSON'),
        symbol: TokenSymbol('Chain'),
      ),
    });
    registry.failure = null;
    registry.entries[token.address] = registryEntry;
    expect(
      (await resolver.resolveMany(Cluster.devnet, [
        token,
      ]))[token.address]?.image,
      registryLogo,
    );
  });

  test('does no lookups for empty input', () async {
    expect(await resolver.resolveMany(Cluster.mainnet, []), isEmpty);
    expect(offchain.requests, isEmpty);
    expect(registry.requests, isEmpty);
  });
}
