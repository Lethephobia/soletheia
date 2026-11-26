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

  static const _outerCorner = Radius.circular(16);
  static const _emptyPadding = EdgeInsets.symmetric(vertical: 16);
  static const _rowSpacing = 2.0;

  final Cluster cluster;
  final Lamports lamports;
  final List<TokenHolding> tokens;
  final Map<MintAccountAddress, TokenDisplayInfo> displayInfos;
  final MintAccountAddress? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return CustomScrollView(
      key: const PageStorageKey('token-list'),
      primary: false,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: SolBalanceCard(cluster: cluster, lamports: lamports),
          ),
        ),
        SliverPadding(
          padding: Bp.of(context) == Bp.compact
              ? const EdgeInsets.only(bottom: 80)
              : EdgeInsets.zero,
          sliver: tokens.isEmpty
              ? SliverToBoxAdapter(
                  child: Padding(
                    padding: _emptyPadding,
                    child: Text(
                      l10n.tokenSplEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              : SliverList.builder(
                  itemCount: tokens.length,
                  itemBuilder: (context, index) {
                    final isLast = index == tokens.length - 1;
                    final token = tokens[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: _rowSpacing),
                      child: Material(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.vertical(
                          top: index == 0 ? _outerCorner : Radius.zero,
                          bottom: isLast ? _outerCorner : Radius.zero,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: TokenBalanceTile(
                          token: token,
                          info: displayInfos[token.mintAccount.address]!,
                          selected: token.mintAccount.address == selected,
                          onTap: () {
                            TokenHoldingDetailRoute(
                              mint: base58.encode(
                                token.mintAccount.address.value.bytes,
                              ),
                            ).go(context);
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
