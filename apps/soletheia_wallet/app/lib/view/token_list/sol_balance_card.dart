import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'sol_balance_menu.dart';

class SolBalanceCard extends StatelessWidget {
  const SolBalanceCard({
    super.key,
    required this.cluster,
    required this.lamports,
  });

  final Cluster cluster;
  final Lamports lamports;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: TokenAvatar.radius,
                  backgroundColor: Colors.black,
                  child: Image(
                    image: AssetImage('assets/solana/logomark.png'),
                    width: 22,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SelectionArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                lamports.toSol().toDecimalString(),
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.tokenSolUnit,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          clusterLabel(l10n, cluster),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SolBalanceMenu(lamports: lamports, cluster: cluster),
              ],
            ),
            if (cluster == Cluster.devnet && lamports.value == BigInt.zero)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.solAirdropPreview)),
                      );
                    },
                    child: Text(l10n.solRequestAirdrop),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
