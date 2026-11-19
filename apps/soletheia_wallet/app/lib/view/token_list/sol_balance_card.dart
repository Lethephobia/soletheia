import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';

class SolBalanceCard extends StatelessWidget {
  const SolBalanceCard({super.key, required this.lamports});

  final Lamports lamports;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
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
            Flexible(
              child: FittedBox(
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
                      AppLocalizations.of(context).tokenSolUnit,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
