import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_menu_button.dart';
import '../l10n.dart';
import '../responsive.dart';
import 'token_balances_builder.dart';
import 'token_displayed_holding.dart';

class TokenDetailScaffold extends StatelessWidget {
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
  final Widget Function(TokenHolding, TokenDisplayInfo)? flexibleTitleBuilder;
  final Widget Function(TokenHolding, TokenDisplayInfo) sliverBuilder;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final body = TokenBalancesBuilder.sliver(
      showStatus: !wide,
      builder: (_, _, tokens, displayInfos) {
        final token = tokenDisplayedHolding(tokens, mint);
        if (token != null) {
          return sliverBuilder(token, displayInfos[token.mintAccount.address]!);
        }
        final l10n = AppLocalizations.of(context);
        return SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Text(
              tokens.isEmpty ? l10n.tokenSplEmpty : l10n.tokenMissingHolding,
            ),
          ),
        );
      },
    );
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final buildFlexibleTitle = flexibleTitleBuilder;
    final actions = wide ? null : const [AccountMenuButton()];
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
        child: SelectionArea(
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
                      builder: (_, _, tokens, displayInfos) {
                        final token = tokenDisplayedHolding(tokens, mint);
                        if (token == null) return Text(title);
                        return buildFlexibleTitle(
                          token,
                          displayInfos[token.mintAccount.address]!,
                        );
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
