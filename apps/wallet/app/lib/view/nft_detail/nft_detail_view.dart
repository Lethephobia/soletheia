import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../shell/account_tokens.dart';
import '../../token.dart';
import 'nft_detail.dart';
import 'nft_detail_view_model.dart';

class NftDetailView extends ConsumerWidget {
  const NftDetailView({super.key, required this.assetId});

  final String assetId;

  static const _spacing = 16.0;
  static const _progressHeight = 4.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(
      nftDetailViewModelProvider(
        assetId,
        owner: AccountTokensShell.addressOf(context),
      ),
    );
    final nft = detail.nft;
    final l10n = AppLocalizations.of(context);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final title = nft == null || (nft.name == null && nft.symbol == null)
        ? l10n.nftDetailTitle
        : nftDisplayName(nft);
    final symbol = nft?.symbol?.value.trim();
    return TokenDetailScaffold(
      address: assetId,
      title: title,
      subtitle: symbol != null && symbol.isNotEmpty && symbol != title
          ? symbol
          : null,
      progress: wide
          ? null
          : SizedBox(
              height: _progressHeight,
              child: detail.isRefreshing
                  ? LinearProgressIndicator(
                      semanticsLabel: l10n.nftCollectionRefreshing,
                    )
                  : null,
            ),
      body: nft != null
          ? DetailPaneContent.sliver(
              padding: const EdgeInsets.all(_spacing),
              sliver: SliverToBoxAdapter(
                child: NftDetail(
                  nft,
                  account: detail.account,
                  canSend: detail.transfer != null,
                ),
              ),
            )
          : SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: detail.isLoading
                    ? CircularProgressIndicator(
                        semanticsLabel: l10n.nftCollectionLoading,
                      )
                    : Text(l10n.nftDetailMissing),
              ),
            ),
    );
  }
}
