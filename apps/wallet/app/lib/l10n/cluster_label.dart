import 'package:application/network.dart';

import 'app_localizations.dart';

String clusterLabel(AppLocalizations l10n, Cluster cluster) {
  return switch (cluster) {
    Cluster.mainnet => l10n.clusterMainnet,
    Cluster.devnet => l10n.clusterDevnet,
    Cluster.testnet => l10n.clusterTestnet,
  };
}
