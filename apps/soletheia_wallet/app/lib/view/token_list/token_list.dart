import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';
import '../../token.dart';
import 'fungible_token_list.dart';
import 'non_fungible_token_grid.dart';
import 'sol_balance_card.dart';

class TokenList extends ConsumerStatefulWidget {
  const TokenList({
    super.key,
    required this.nonFungible,
    this.selectedMint,
    this.selectedSample,
  });

  final bool nonFungible;
  final String? selectedMint;
  final SampleNft? selectedSample;

  @override
  ConsumerState<TokenList> createState() => _TokenListState();
}

class _TokenListState extends ConsumerState<TokenList> {
  static const _sectionSpacing = 12.0;
  final _scroll = ScrollController();
  double _inactiveTabOffset = 0;

  @override
  void didUpdateWidget(TokenList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nonFungible == widget.nonFungible || !_scroll.hasClients) {
      return;
    }
    final offset = _inactiveTabOffset;
    _inactiveTabOffset = _scroll.offset;
    final nonFungible = widget.nonFungible;
    // The newly visible list determines the scroll extent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          widget.nonFungible != nonFungible ||
          !_scroll.hasClients) {
        return;
      }
      final position = _scroll.position;
      _scroll.jumpTo(
        offset.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final balances = ref.watch(tokenBalancesProvider).value;
    final l10n = AppLocalizations.of(context);
    return CustomScrollView(
      key: const PageStorageKey('token-list'),
      controller: _scroll,
      slivers: [
        if (balances != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: _sectionSpacing),
              child: SolBalanceCard(
                cluster: balances.cluster,
                lamports: balances.lamports,
              ),
            ),
          ),
        PinnedHeaderSliver(
          child: Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: TabBar.secondary(
              tabs: [
                Tab(text: l10n.tokenFungibleTab),
                Tab(text: l10n.tokenNonFungibleTab),
              ],
              onTap: (index) {
                if ((index == 0 && widget.selectedSample != null) ||
                    (index == 1 && widget.selectedMint != null)) {
                  const TokenListRoute().go(context);
                }
              },
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.only(top: _sectionSpacing),
          sliver: widget.nonFungible
              ? NonFungibleTokenGrid(selected: widget.selectedSample)
              : TokenBalancesBuilder.sliver(
                  builder: (_, _, tokens, infos) {
                    return FungibleTokenList(
                      tokens: tokens,
                      displayInfos: infos,
                      selected: tokenDisplayedHolding(
                        tokens,
                        widget.selectedMint,
                      )?.mintAccount.address,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
