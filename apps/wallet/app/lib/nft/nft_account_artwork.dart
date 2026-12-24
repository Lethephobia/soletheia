import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../token/token_avatar_view_model.dart';

/// Artwork resolved from an account, including assets outside the wallet.
class NftAccountArtwork extends ConsumerWidget {
  const NftAccountArtwork.thumbnail(this.image, {super.key, this.size = 36})
    : _preview = false;

  const NftAccountArtwork.preview(this.image, {super.key})
    : size = 400,
      _preview = true;

  final TokenImageUri? image;
  final double size;
  final bool _preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = Icon(
      Icons.image_outlined,
      size: _preview ? 48 : 24,
      color: colors.onSurfaceVariant,
    );
    final uri = image;
    final provider =
        uri == null ||
            uri.value.host.isEmpty ||
            !(uri.value.isScheme('https') || uri.value.isScheme('http'))
        ? null
        : ref.watch(
            tokenAvatarViewModelProvider(
              uri,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .ceil(),
            ),
          );
    final artwork = Material(
      borderRadius: BorderRadius.circular(_preview ? 16 : 8),
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: provider == null
          ? placeholder
          : Image(
              image: provider,
              fit: _preview ? BoxFit.contain : BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
    if (!_preview) return SizedBox.square(dimension: size, child: artwork);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: size),
        child: AspectRatio(aspectRatio: 1, child: artwork),
      ),
    );
  }
}
