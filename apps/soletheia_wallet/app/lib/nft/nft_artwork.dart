import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

class NftArtwork extends StatelessWidget {
  const NftArtwork(this.imageUri, {super.key});

  final TokenImageUri? imageUri;
  static const _iconSize = 48.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerLow,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: colors.onSurfaceVariant,
          size: _iconSize,
        ),
      ),
    );
    final uri = imageUri?.value;
    if (uri == null ||
        uri.host.isEmpty ||
        !(uri.isScheme('https') || uri.isScheme('http'))) {
      return placeholder;
    }
    return Image.network(
      uri.toString(),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
