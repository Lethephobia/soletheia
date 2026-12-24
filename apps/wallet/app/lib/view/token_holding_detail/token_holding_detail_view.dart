import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../shell/account_tokens.dart';
import '../../token.dart';
import 'token_holding_detail.dart';
import 'token_holding_detail_view_model.dart';

class TokenHoldingDetailView extends ConsumerWidget {
  const TokenHoldingDetailView({super.key, required this.mint});

  final String mint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner = AccountTokensShell.addressOf(context);
    final detail = ref.watch(
      tokenHoldingDetailViewModelProvider(mint, owner: owner),
    );
    return TokenDetailScaffold(
      address: mint,
      title: l10n.tokenHoldingDetailTitle,
      flexibleTitle: detail == null
          ? Text(l10n.tokenHoldingDetailTitle)
          : TokenAmountLabel(
              selectable: true,
              amount: detail.holding.totalAmount.toDecimalString(
                detail.holding.mintAccount.decimals,
              ),
              symbol: detail.info.symbol,
              maxLines: 1,
              symbolStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      body: TokenBalancesBuilder.sliver(
        showStatus: !PaneBreakpoint.of(context).isAtLeast(Bp.expanded),
        builder: (balances) {
          if (detail != null) {
            return TokenHoldingDetail(
              detail.holding,
              info: detail.info,
              readOnly: owner != null,
            );
          }
          if (balances.needsMint(mint)) {
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                balances.tokens.isEmpty
                    ? l10n.tokenSplEmpty
                    : l10n.tokenMissingHolding,
              ),
            ),
          );
        },
      ),
    );
  }
}
