import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/token_list.dart';
import '../../token.dart';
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
  static const _rowSpacing = 2.0;

  final Cluster cluster;
  final Lamports lamports;
  final List<TokenHolding> tokens;
  final Map<MintAccountAddress, TokenDisplayInfo> displayInfos;
  final MintAccountAddress? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surfaceContainerLow;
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
        PinnedHeaderSliver(
          child: ColoredBox(
            color: theme.scaffoldBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.only(bottom: _rowSpacing),
              child: TokenSectionHeading(l10n.tokenSplHeading, color: surface),
            ),
          ),
        ),
        SliverPadding(
          padding: Bp.of(context) == Bp.compact
              ? const EdgeInsets.only(bottom: 80)
              : EdgeInsets.zero,
          sliver: SliverList.builder(
            itemCount: tokens.isEmpty ? 1 : tokens.length,
            itemBuilder: (context, index) {
              final isLast = tokens.isEmpty || index == tokens.length - 1;
              final token = tokens.isEmpty ? null : tokens[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: _rowSpacing),
                child: Material(
                  color: surface,
                  borderRadius: BorderRadius.vertical(
                    bottom: isLast ? _outerCorner : Radius.zero,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: token == null
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.tokenSplEmpty,
                            textAlign: TextAlign.center,
                          ),
                        )
                      : TokenBalanceTile(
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
