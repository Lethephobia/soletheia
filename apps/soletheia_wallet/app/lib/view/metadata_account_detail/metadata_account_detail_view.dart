import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'metadata_account_detail.dart';
import 'metadata_account_detail_view_model.dart';

class MetadataAccountDetailView extends ConsumerWidget {
  const MetadataAccountDetailView({
    super.key,
    required this.mint,
    required this.metadataAddress,
  });

  final String mint;
  final String metadataAddress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final metadata = ref.watch(
      metadataAccountDetailViewModelProvider(mint, metadataAddress),
    );
    return TokenDetailScaffold(
      mint: mint,
      title: l10n.metadataAccountDetailTitle,
      sliverBuilder: (_, _) {
        if (metadata != null) return MetadataAccountDetail(metadata: metadata);
        return SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text(l10n.tokenMetadataUnavailable)),
        );
      },
    );
  }
}
