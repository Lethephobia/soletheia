import 'dart:async';

import 'package:application/network.dart';

class TestNetworkRepository implements NetworkRepository {
  final _endpoints = {
    for (final cluster in Cluster.values) cluster: cluster.defaultEndpoint,
  };
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Map<Cluster, RpcEndpoint>> watchEndpoints() async* {
    yield Map.of(_endpoints);
    yield* _changes.stream.map((_) => Map.of(_endpoints));
  }

  @override
  Future<void> saveEndpoint(Cluster cluster, RpcEndpoint endpoint) async {
    _endpoints[cluster] = endpoint;
    _changes.add(null);
  }

  Future<void> close() => _changes.close();
}
