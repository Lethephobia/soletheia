import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'fungible_token_list.dart';
import 'non_fungible_token_grid.dart';
import 'sol_balance_card.dart';

class TokenList extends ConsumerWidget {
  const TokenList({
    super.key,
    required this.nonFungible,
    this.selectedMint,
    this.selectedSample,
  });

  final bool nonFungible;
  final String? selectedMint;
  final SampleNft? selectedSample;

  static const _sectionSpacing = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(tokenBalancesProvider).value;
    final l10n = AppLocalizations.of(context);
    return CustomScrollView(
      key: nonFungible
          ? const PageStorageKey('non-fungible-tokens')
          : const PageStorageKey('fungible-tokens'),
      primary: false,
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
            child: TabBar.secondary(
              tabs: [
                Tab(text: l10n.tokenFungibleTab),
                Tab(text: l10n.tokenNonFungibleTab),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.only(top: _sectionSpacing),
          sliver: nonFungible
              ? NonFungibleTokenGrid(selected: selectedSample)
              : TokenBalancesBuilder.sliver(
                  builder: (_, _, tokens, infos) {
                    return FungibleTokenList(
                      tokens: tokens,
                      displayInfos: infos,
                      selected: tokenDisplayedHolding(
                        tokens,
                        selectedMint,
                      )?.mintAccount.address,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
