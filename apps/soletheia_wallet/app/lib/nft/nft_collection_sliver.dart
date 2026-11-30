import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class NftCollectionSliver extends StatelessWidget {
  const NftCollectionSliver({
    super.key,
    required this.state,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<List<Nft>> state;
  final VoidCallback onRetry;
  final Widget Function(List<Nft>) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (state) {
      case AsyncData(:final value):
        return builder(value);
      case AsyncLoading():
        return const SliverToBoxAdapter(
          child: Center(child: CircularProgressIndicator()),
        );
      case AsyncError(:final value):
        final error = SliverToBoxAdapter(
          child: Column(
            children: [
              Text(
                value == null ? l10n.nftLoadError : l10n.nftRefreshError,
                textAlign: TextAlign.center,
              ),
              TextButton(onPressed: onRetry, child: Text(l10n.nftRetry)),
            ],
          ),
        );
        if (value == null) return error;
        return SliverMainAxisGroup(slivers: [error, builder(value)]);
    }
  }
}
