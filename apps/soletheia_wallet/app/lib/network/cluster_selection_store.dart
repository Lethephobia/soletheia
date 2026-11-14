import 'package:application/network.dart';
import 'package:infrastructure/preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../preferences.dart';

part 'cluster_selection_store.g.dart';

@Riverpod(keepAlive: true)
ClusterSelectionStore clusterSelectionStore(Ref ref) {
  return PreferencesClusterSelectionStore(
    ref.watch(sharedPreferencesAsyncProvider),
  );
}
