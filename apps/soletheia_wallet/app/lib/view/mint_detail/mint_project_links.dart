import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'mint_detail_view_model.dart';
import 'mint_project_link_brand.dart';

class MintProjectLinks extends ConsumerWidget {
  const MintProjectLinks({super.key, required this.mint});

  static const _spacing = 4.0;
  static const _bottomPadding = EdgeInsets.only(bottom: 16);
  static const _iconSize = 18.0;

  final MintAccount mint;

  Widget _icon(MintProjectLinkBrand brand, Color color, String service) {
    if (brand == MintProjectLinkBrand.telegram) {
      return Icon(Icons.send_outlined, color: color, semanticLabel: service);
    }
    final variant = color == Colors.black ? 'black' : 'white';
    return Image.asset(
      'assets/project_links/${brand.name}_$variant.png',
      width: _iconSize,
      height: _iconSize,
      cacheWidth: (_iconSize * 4).round(),
      fit: BoxFit.contain,
      semanticLabel: service,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metadata = ref.watch(
      mintDetailViewModelProvider(mint).select((state) => state.offchain),
    );
    if (metadata == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final extensions = metadata.extensions;
    final website = metadata.externalUrl ?? extensions?.website;
    final color = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
    final links = <Widget>[
      if (website != null)
        MetadataUriLink.button(
          website.value,
          label: website.value.host.replaceFirst(RegExp(r'^www\.'), ''),
          icon: Icon(Icons.link, semanticLabel: l10n.tokenWebsite),
        ),
      for (final (service, link, brand) in [
        (l10n.mintDetailSocialX, extensions?.twitter, MintProjectLinkBrand.x),
        (
          l10n.mintDetailSocialTelegram,
          extensions?.telegram,
          MintProjectLinkBrand.telegram,
        ),
        (
          l10n.mintDetailTelegramAnnouncements,
          extensions?.tgann,
          MintProjectLinkBrand.telegram,
        ),
        (
          l10n.mintDetailTelegramGroup,
          extensions?.tggroup,
          MintProjectLinkBrand.telegram,
        ),
        (
          l10n.mintDetailSocialDiscord,
          extensions?.discord,
          MintProjectLinkBrand.discord,
        ),
        (
          l10n.mintDetailSocialGitHub,
          extensions?.github,
          MintProjectLinkBrand.github,
        ),
      ])
        if (link?.value case final uri?)
          if (brand.labelFor(uri) case final label?)
            MetadataUriLink.button(
              uri,
              label: label,
              icon: _icon(brand, color, service),
            )
          else
            MetadataUriLink.button(
              uri,
              label: uri.host,
              icon: Icon(Icons.open_in_new, color: color),
            ),
    ];
    if (links.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: _bottomPadding,
      child: Wrap(spacing: _spacing, children: links),
    );
  }
}
