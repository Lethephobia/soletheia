import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_summary_card.dart';
import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../shell/account_tokens.dart';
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
    final owner = AccountTokensShell.addressOf(context);
    final balances = ref.watch(tokenListViewModelProvider(owner: owner)).value;
    final nfts = _watchNfts
        ? ref.watch(nftListViewModelProvider(owner: owner))
        : null;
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
          padding: owner == null
              ? ListDetailPanes.listPadding
              : ListDetailPanes.listPadding.copyWith(top: 8),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: _sectionSpacing),
                  child: owner == null
                      ? SolBalanceCard(lamports: balances?.lamports)
                      : AccountSummaryCard(
                          address: owner,
                          lamports: balances?.lamports,
                        ),
                ),
              ),
              PinnedHeaderSliver(
                child: Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TabBar(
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
              if (!widget.nonFungible && balances != null)
                if (balances.isLoadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (balances.nextCursor case final cursor?)
                  SliverLayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.remainingCacheExtent > 0) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (context.mounted) {
                            ref
                                .read(
                                  tokenListViewModelProvider(owner: owner)
                                      .notifier,
                                )
                                .loadMore(cursor);
                          }
                        });
                      }
                      return const SliverToBoxAdapter();
                    },
                  ),
            ],
          ),
        ),
      ],
    );
  }
}
