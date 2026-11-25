import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/token_list.dart';
import 'sol_balance_card.dart';
import 'token_balance_tile.dart';

class TokenList extends StatelessWidget {
  const TokenList({
    super.key,
    required this.cluster,
    required this.lamports,
    required this.tokens,
    required this.displayInfos,
    this.selected,
  });
  final Cluster cluster;
  final Lamports lamports;
  final List<TokenHolding> tokens;
  final Map<MintAccountAddress, TokenDisplayInfo> displayInfos;
  final MintAccountAddress? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView.builder(
      key: const PageStorageKey('token-list'),
      primary: false,
      padding: Bp.of(context) == Bp.compact
          ? const EdgeInsets.only(bottom: 80)
          : EdgeInsets.zero,
      itemCount: 2 + (tokens.isEmpty ? 1 : tokens.length),
      itemBuilder: (context, index) {
        if (index == 0) {
          return SolBalanceCard(cluster: cluster, lamports: lamports);
        }
        if (index == 1) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Text(
              l10n.tokenSplHeading,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          );
        }
        if (tokens.isEmpty) {
          return Text(l10n.tokenSplEmpty, textAlign: TextAlign.center);
        }
        final token = tokens[index - 2];
        const outer = Radius.circular(16);
        const inner = Radius.circular(4);
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.vertical(
              top: index == 2 ? outer : inner,
              bottom: index == tokens.length + 1 ? outer : inner,
            ),
            clipBehavior: Clip.antiAlias,
            child: TokenBalanceTile(
              token: token,
              info: displayInfos[token.mintAccount.address]!,
              selected: token.mintAccount.address == selected,
              onTap: () {
                TokenDetailRoute(
                  mint: base58.encode(token.mintAccount.address.value.bytes),
                ).go(context);
              },
            ),
          ),
        );
      },
    );
  }
}
