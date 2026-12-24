import 'package:application/network.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sqlite.dart';

part 'network_repository.g.dart';

@riverpod
NetworkRepository networkRepository(Ref ref) {
  return SqliteNetworkRepository(ref.watch(walletDatabaseProvider));
}
