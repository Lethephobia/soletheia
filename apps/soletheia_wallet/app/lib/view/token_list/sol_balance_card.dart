import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'sol_balance_actions.dart';

class SolBalanceCard extends StatelessWidget {
  const SolBalanceCard({
    super.key,
    required this.cluster,
    required this.lamports,
  });

  final Cluster cluster;
  final Lamports lamports;

  static const _avatarSpacing = 10.0;
  static const _actionRowSpacing = 12.0;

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
                const SizedBox(width: _avatarSpacing),
                Flexible(
                  child: SelectionArea(
                    child: FittedBox(
                      alignment: AlignmentDirectional.centerStart,
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            lamports.toSol().toDecimalString(),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.tokenSolUnit,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: _actionRowSpacing),
            const SolBalanceActions(),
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
