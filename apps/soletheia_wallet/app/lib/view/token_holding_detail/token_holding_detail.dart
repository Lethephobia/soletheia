import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';
import '../../routing/token_list.dart';
import '../../token.dart';
import 'mint_detail_tile.dart';
import 'token_account_tile.dart';

class TokenHoldingDetail extends StatelessWidget {
  const TokenHoldingDetail(this.token, {super.key, required this.info});

  static const _cardSpacing = 8.0;
  static const _groupSpacing = 16.0;

  final FungibleTokenHolding token;
  final TokenDisplayInfo info;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mint = token.mintAccount;
    final symbol = info.symbol?.value.trim() ?? '';
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: DetailPane.contentPaddingOf(
              context,
              const EdgeInsets.all(_groupSpacing),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TokenBalanceActions(
                  asset: symbol.isEmpty
                      ? tokenDisplayName(mint.address, info)
                      : symbol,
                  onReceive: () => const ReceiveRoute().goRelative(context),
                  onSend: () => TokenSendRoute(
                    mint: mint.address.value.toBase58(),
                  ).push<void>(context),
                ),
                const SizedBox(height: _groupSpacing),
                Semantics(
                  header: true,
                  child: TokenFieldLabel(l10n.tokenHoldingMintHeading),
                ),
                MintDetailTile(mint: mint.address, info: info),
              ],
            ),
          ),
        ),
        PinnedHeaderSliver(
          child: ColoredBox(
            color: theme.colorScheme.surface,
            child: Padding(
              padding: DetailPane.contentPaddingOf(
                context,
                const EdgeInsets.symmetric(horizontal: _groupSpacing),
              ),
              child: Semantics(
                header: true,
                child: TokenFieldLabel(l10n.tokenAccountsHeading),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: DetailPane.contentPaddingOf(
            context,
            const EdgeInsets.fromLTRB(
              _groupSpacing,
              0,
              _groupSpacing,
              _groupSpacing,
            ),
          ),
          sliver: SliverList.separated(
            itemCount: token.accounts.length,
            separatorBuilder: (_, _) => const SizedBox(height: _cardSpacing),
            itemBuilder: (context, index) {
              return TokenAccountTile(
                account: token.accounts[index],
                decimals: mint.decimals,
                info: info,
              );
            },
          ),
        ),
      ],
    );
  }
}
