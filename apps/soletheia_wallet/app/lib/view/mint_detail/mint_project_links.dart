import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'mint_detail_view_model.dart';

class MintProjectLinks extends ConsumerWidget {
  const MintProjectLinks({super.key, required this.mint});

  final MintAccount mint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final metadata = ref.watch(
      mintDetailViewModelProvider(mint).select((state) => state.offchain),
    );
    if (metadata == null) return const SizedBox.shrink();
    final extensions = metadata.extensions;
    final website = metadata.externalUrl ?? extensions?.website;
    return TokenDetailSection(
      children: [
        if (website != null)
          TokenDetailField(
            label: l10n.tokenWebsite,
            value: MetadataUriLink(website.value),
          ),
        for (final (label, link) in [
          (l10n.mintDetailSocialX, extensions?.twitter),
          (l10n.mintDetailSocialTelegram, extensions?.telegram),
          (l10n.mintDetailTelegramAnnouncements, extensions?.tgann),
          (l10n.mintDetailTelegramGroup, extensions?.tggroup),
          (l10n.mintDetailSocialDiscord, extensions?.discord),
          (l10n.mintDetailSocialGitHub, extensions?.github),
        ])
          if (link != null)
            TokenDetailField(label: label, value: MetadataUriLink(link.value)),
      ],
    );
  }
}
