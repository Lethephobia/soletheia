import 'package:application/network.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class PreferencesClusterSelectionStore implements ClusterSelectionStore {
  const PreferencesClusterSelectionStore(this._preferences);

  static const _key = 'selectedCluster';
  final SharedPreferencesAsync _preferences;

  @override
  Future<Cluster?> read() async {
    final name = await _preferences.getString(_key);
    return Cluster.values.asNameMap()[name];
  }

  @override
  Future<void> write(Cluster cluster) {
    return _preferences.setString(_key, cluster.name);
  }
}
