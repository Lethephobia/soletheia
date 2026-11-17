import 'rpc_endpoint.dart';

enum Cluster {
  mainnet(
    'https://api.mainnet.solana.com',
    '5eykt4UsFv8P8NJdTREpY1vzqKqZKvdpKuc147dw2N9d',
  ),
  devnet(
    'https://api.devnet.solana.com',
    'EtWTRABZaYq6iMfeYKouRu166VU2xqa1wcaWoxPkrZBG',
  ),
  testnet(
    'https://api.testnet.solana.com',
    '4uhcVJyU9pJkvQyS88uRDiswHXSCkY3zQawwpjk2NsNY',
  );

  const Cluster(this._defaultEndpointUrl, this.genesisHash);

  final String _defaultEndpointUrl;
  final String genesisHash;

  RpcEndpoint get defaultEndpoint =>
      RpcEndpoint(Uri.parse(_defaultEndpointUrl));
}
