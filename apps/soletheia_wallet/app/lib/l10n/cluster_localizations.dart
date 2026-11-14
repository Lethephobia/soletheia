import 'package:application/network.dart';

import 'app_localizations.dart';

extension ClusterLocalizations on AppLocalizations {
  String clusterLabel(Cluster cluster) {
    return switch (cluster) {
      Cluster.mainnet => clusterMainnet,
      Cluster.devnet => clusterDevnet,
      Cluster.testnet => clusterTestnet,
    };
  }
}
