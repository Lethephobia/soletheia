import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'fungible_token_list.dart';
import 'nft_list_view_model.dart';
import 'non_fungible_token_grid.dart';
import 'sol_balance_card.dart';
import 'token_list_view_model.dart';

class TokenList extends ConsumerStatefulWidget {
  const TokenList({
    super.key,
    required this.nonFungible,
    this.selectedMint,
    this.selectedAssetId,
  });

  final bool nonFungible;
  final String? selectedMint;
  final String? selectedAssetId;

  @override
  ConsumerState<TokenList> createState() => _TokenListState();
}

class _TokenListState extends ConsumerState<TokenList> {
  // Start on first use and keep the owner watch while switching tabs.
  late bool _watchNfts = widget.nonFungible;

  @override
  void didUpdateWidget(TokenList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.nonFungible) _watchNfts = true;
  }

  static const _sectionSpacing = 12.0;

  @override
  Widget build(BuildContext context) {
    final balances = ref.watch(tokenListViewModelProvider).value;
    final nfts = _watchNfts ? ref.watch(nftListViewModelProvider) : null;
    final l10n = AppLocalizations.of(context);
    final isRefreshing = widget.nonFungible
        ? nfts!.hasError && nfts.hasValue
        : balances?.isRetrying ?? false;
    return CustomScrollView(
      key: widget.nonFungible
          ? const PageStorageKey('non-fungible-tokens')
          : const PageStorageKey('fungible-tokens'),
      primary: false,
      slivers: [
        SliverPadding(
          padding: ListDetailLayout.listPadding,
          sliver: SliverMainAxisGroup(
            slivers: [
              if (balances != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: _sectionSpacing),
                    child: SolBalanceCard(lamports: balances.lamports),
                  ),
                ),
              PinnedHeaderSliver(
                child: Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TabBar.secondary(
                        tabs: [
                          Tab(text: l10n.tokenFungibleTab),
                          Tab(text: l10n.tokenNonFungibleTab),
                        ],
                      ),
                      SizedBox(
                        height: _sectionSpacing,
                        child: isRefreshing
                            ? Align(
                                alignment: Alignment.topCenter,
                                child: LinearProgressIndicator(
                                  semanticsLabel: widget.nonFungible
                                      ? l10n.nftCollectionRefreshing
                                      : l10n.tokenBalancesRefreshing,
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.nonFungible)
                NftCollectionSliver(
                  state: nfts!,
                  showStatus: !nfts.hasValue,
                  builder: (assets) {
                    return NonFungibleTokenGrid(
                      nfts: assets,
                      selectedAssetId: widget.selectedAssetId,
                    );
                  },
                )
              else
                TokenBalancesBuilder.sliver(
                  showStatus: balances == null,
                  builder: (state) {
                    return FungibleTokenList(
                      tokens: state.tokens,
                      displayInfos: state.displayInfos,
                      selected: state
                          .holdingFor(widget.selectedMint)
                          ?.mintAccount
                          .address,
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
