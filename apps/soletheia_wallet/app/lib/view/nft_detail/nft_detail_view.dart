import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../token_list/nft_list_view_model.dart';

class NftDetailView extends ConsumerWidget {
  const NftDetailView({super.key, required this.assetId});

  final String assetId;
  static const _padding = EdgeInsets.all(16);
  static const _artSize = 384.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nftListViewModelProvider);
    final nft = state.value
        ?.where((asset) => asset.id.value.toBase58() == assetId)
        .firstOrNull;
    final l10n = AppLocalizations.of(context);
    final surface = Theme.of(context).colorScheme.surface;
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        title: Text(
          nft == null ? l10n.nftDetailTitle : nftDisplayName(nft),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          primary: false,
          slivers: [
            SliverPadding(
              padding: DetailPane.contentPaddingOf(context, _padding),
              sliver: NftCollectionSliver(
                state: state,
                onRetry: ref.read(nftListViewModelProvider.notifier).retry,
                builder: (_) {
                  return SliverToBoxAdapter(
                    child: nft == null
                        ? Center(child: Text(l10n.nftDetailMissing))
                        : Align(
                            alignment: AlignmentDirectional.topStart,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: _artSize,
                              ),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: NftArtwork(nft),
                              ),
                            ),
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) return scaffold;
    return Card.filled(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
