import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class NftCollectionSliver extends StatelessWidget {
  const NftCollectionSliver({
    super.key,
    required this.state,
    required this.builder,
    this.showStatus = true,
  });

  final AsyncValue<List<Nft>> state;
  final bool showStatus;
  final Widget Function(List<Nft>) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      AsyncData(:final value) => builder(value),
      AsyncError(value: final assets?) => SliverMainAxisGroup(
        slivers: [
          if (showStatus)
            SliverToBoxAdapter(
              child: LinearProgressIndicator(
                semanticsLabel: l10n.nftCollectionRefreshing,
              ),
            ),
          builder(assets),
        ],
      ),
      AsyncLoading() || AsyncError() =>
        showStatus
            ? SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.nftCollectionLoading,
                  ),
                ),
              )
            : const SliverToBoxAdapter(),
    };
  }
}
