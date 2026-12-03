import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../responsive.dart';
import '../view/token_holding_detail/token_holding_detail_view_model.dart';
import '../wallet_account/wallet_account_menu_button.dart';
import 'token_balances_builder.dart';

class TokenDetailScaffold extends ConsumerWidget {
  const TokenDetailScaffold({
    super.key,
    required this.mint,
    required this.title,
    this.flexibleTitleBuilder,
    required this.sliverBuilder,
    this.expandedHeight,
  });

  final double? expandedHeight;
  final String mint;
  final String title;
  final Widget Function(FungibleTokenHolding, TokenDisplayInfo)?
  flexibleTitleBuilder;
  final Widget Function(FungibleTokenHolding, TokenDisplayInfo) sliverBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(tokenHoldingDetailViewModelProvider(mint));
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final body = TokenBalancesBuilder.sliver(
      showStatus: !wide,
      builder: (balances) {
        if (detail != null) {
          return sliverBuilder(detail.holding, detail.info);
        }
        final l10n = AppLocalizations.of(context);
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
    );
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final buildFlexibleTitle = flexibleTitleBuilder;
    final actions = wide ? null : const [WalletAccountMenuButton()];
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: buildFlexibleTitle == null
          ? AppBar(
              centerTitle: false,
              backgroundColor: surface,
              scrolledUnderElevation: 0,
              title: Text(title),
              actions: actions,
            )
          : null,
      body: SafeArea(
        child: DetailSelectionArea(
          child: CustomScrollView(
            primary: false,
            key: PageStorageKey(mint),
            slivers: [
              if (buildFlexibleTitle != null)
                Theme(
                  // SliverAppBar.medium uses headlineSmall for its expanded title.
                  // Medium flexible uses headlineMedium.
                  data: theme.copyWith(
                    textTheme: theme.textTheme.copyWith(
                      headlineSmall: theme.textTheme.headlineMedium,
                    ),
                  ),
                  child: SliverAppBar.medium(
                    expandedHeight: expandedHeight,
                    primary: false,
                    centerTitle: false,
                    backgroundColor: surface,
                    scrolledUnderElevation: 0,
                    title: TokenBalancesBuilder(
                      showStatus: false,
                      builder: (_) {
                        if (detail == null) return Text(title);
                        return buildFlexibleTitle(detail.holding, detail.info);
                      },
                    ),
                    actions: actions,
                  ),
                ),
              body,
            ],
          ),
        ),
      ),
    );
    if (!wide) return scaffold;
    return Card.filled(
      color: surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
