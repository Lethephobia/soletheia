import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:soletheia/inscription.dart';
import 'package:soletheia/json.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/transaction.dart';

import '../support/test_cluster_selection_store.dart';
import '../support/test_network_repository.dart';

void main() {
  late TestNetworkRepository network;
  late ProviderContainer container;

  setUp(() async {
    network = TestNetworkRepository();
    addTearDown(network.close);
    container = ProviderContainer.test(
      overrides: [
        clusterSelectionStoreProvider.overrideWithValue(
          TestClusterSelectionStore(),
        ),
        networkRepositoryProvider.overrideWithValue(network),
      ],
    );
    await container.listen(currentRpcEndpointProvider.future, (_, _) {}).read();
  });

  test('services share clients and follow the active endpoint', () async {
    final history = container.listen(
      transactionHistoryReaderProvider,
      (_, _) {},
    );
    final blockhash = container.listen(blockhashReaderProvider, (_, _) {});
    final simulator = container.listen(
      transactionSimulatorProvider,
      (_, _) {},
    );
    final sender = container.listen(transactionSenderProvider, (_, _) {});
    final first = history.read() as JsonRpcTransactionHistoryReader;
    expect(first.client.endpoint, Cluster.mainnet.defaultEndpoint.value);
    final deserializer = container.read(jsonDeserializerProvider);
    expect(first.client.deserializer, same(deserializer));
    expect(first.webSocketClient.deserializer, same(deserializer));
    final verifier =
        container.read(rpcEndpointVerifierProvider) as JsonRpcEndpointVerifier;
    expect(verifier.deserializer, same(deserializer));
    expect(
      first.client,
      same((blockhash.read() as JsonRpcBlockhashReader).client),
    );
    expect(
      first.client,
      same((simulator.read() as JsonRpcTransactionSimulator).client),
    );
    expect(
      first.client,
      same((sender.read() as JsonRpcTransactionSender).client),
    );
    expect(
      first.webSocketClient,
      same(container.read(jsonRpcWebSocketClientProvider)),
    );

    final devnet = RpcEndpoint(Uri.parse('https://dev.example/rpc?key=abc'));
    await network.saveEndpoint(Cluster.devnet, devnet);
    await container.pump();
    expect(history.read(), same(first));

    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await container.pump();
    final second = history.read() as JsonRpcTransactionHistoryReader;
    expect(second.client.endpoint, devnet.value);
    expect(
      second.webSocketClient.endpoint,
      devnet.value.replace(scheme: 'wss'),
    );
    expect(
      second.client,
      same((blockhash.read() as JsonRpcBlockhashReader).client),
    );
    expect(
      second.client,
      same((simulator.read() as JsonRpcTransactionSimulator).client),
    );
    expect(
      second.client,
      same((sender.read() as JsonRpcTransactionSender).client),
    );

    final local = RpcEndpoint(Uri.parse('http://localhost:8899/rpc'));
    await network.saveEndpoint(Cluster.devnet, local);
    await container.pump();
    final third = history.read() as JsonRpcTransactionHistoryReader;
    expect(third.client.endpoint, local.value);
    expect(third.webSocketClient.endpoint, local.value.replace(scheme: 'ws'));
    expect(
      third.client,
      same((blockhash.read() as JsonRpcBlockhashReader).client),
    );
    expect(
      third.client,
      same((simulator.read() as JsonRpcTransactionSimulator).client),
    );
    expect(
      third.client,
      same((sender.read() as JsonRpcTransactionSender).client),
    );
  });

  test(
    'submission tracking follows the active cluster for both reads',
    () async {
      final tracker = container.listen(
        transactionSubmissionTrackerProvider,
        (_, _) {},
      );
      final first = tracker.read() as DefaultTransactionSubmissionTracker;
      expect(
        first.confirmationReader,
        same(container.read(transactionConfirmationReaderProvider)),
      );
      expect(
        first.expirationReader,
        same(container.read(blockhashExpirationReaderProvider)),
      );
      final client =
          (first.expirationReader as JsonRpcBlockhashExpirationReader).client;
      expect(client, same(container.read(jsonRpcClientProvider)));

      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await container.pump();
      final second = tracker.read() as DefaultTransactionSubmissionTracker;
      final expiration =
          second.expirationReader as JsonRpcBlockhashExpirationReader;
      final confirmation =
          second.confirmationReader as JsonRpcTransactionConfirmationReader;
      expect(expiration.client.endpoint, Cluster.devnet.defaultEndpoint.value);
      expect(expiration.client, same(confirmation.client));
      expect(
        confirmation.webSocketClient,
        same(container.read(jsonRpcWebSocketClientProvider)),
      );
    },
  );

  test('inscription and metadata readers follow the active RPC', () async {
    final inscription = container.listen(inscriptionReaderProvider, (_, _) {});
    final resolver = container.listen(
      tokenDisplayInfoResolverProvider,
      (_, _) {},
    );
    final first = inscription.read();
    final initial = resolver.read() as DefaultTokenDisplayInfoResolver;
    expect(
      initial.offchainReader,
      same(container.read(tokenOffchainMetadataReaderProvider)),
    );

    final devnet = RpcEndpoint(Uri.https('dev.example', '/rpc'));
    await network.saveEndpoint(Cluster.devnet, devnet);
    await container.pump();
    expect(inscription.read(), same(first));
    expect(resolver.read(), same(initial));

    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await container.pump();
    final second = inscription.read();
    final selected = resolver.read() as DefaultTokenDisplayInfoResolver;
    expect(second, isNot(same(first)));
    expect(selected.offchainReader, isNot(same(initial.offchainReader)));

    await network.saveEndpoint(Cluster.devnet, Cluster.devnet.defaultEndpoint);
    await container.pump();
    expect(inscription.read(), isNot(same(second)));
    expect(resolver.read(), isNot(same(selected)));
  });
}
