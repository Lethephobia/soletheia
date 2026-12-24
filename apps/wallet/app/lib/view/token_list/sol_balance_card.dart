import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../../routing/token_list.dart';
import '../../token.dart';

class SolBalanceCard extends StatelessWidget {
  const SolBalanceCard({super.key, required this.lamports});

  final Lamports? lamports;

  static const _avatarSpacing = 10.0;
  static const _actionRowSpacing = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SolAvatar(),
                const SizedBox(width: _avatarSpacing),
                Flexible(
                  child: switch (lamports) {
                    null => Text(
                      l10n.tokenSolUnit,
                      style: theme.textTheme.headlineMedium,
                    ),
                    final amount => SolAmountLabel(
                      lamports: amount,
                      amountStyle: theme.textTheme.headlineMedium,
                    ),
                  },
                ),
              ],
            ),
            const SizedBox(height: _actionRowSpacing),
            TokenBalanceActions(
              asset: l10n.tokenSolUnit,
              onReceive: () => const ReceiveRoute().goRelative(context),
              onSend: () => const TokenSendRoute().push<void>(context),
            ),
          ],
        ),
      ),
    );
  }
}
