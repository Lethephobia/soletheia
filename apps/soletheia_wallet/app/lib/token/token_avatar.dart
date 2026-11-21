import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

class TokenAvatar extends StatelessWidget {
  const TokenAvatar(this.info, {super.key});

  final TokenDisplayInfo info;
  static const radius = 18.0;

  @override
  Widget build(BuildContext context) {
    final image = info.logoUri?.value;
    final symbol = info.symbol?.value ?? '';
    final logo = image != null
        ? ResizeImage.resizeIfNeeded(
            (radius * 2 * MediaQuery.devicePixelRatioOf(context)).ceil(),
            null,
            NetworkImage(image.toString()),
          )
        : null;
    return CircleAvatar(
      radius: radius,
      foregroundImage: logo,
      // Keep the symbol visible when the metadata points to an unavailable image.
      onForegroundImageError: logo == null ? null : (error, stackTrace) {},
      child: symbol.isEmpty
          ? const Icon(Icons.token_outlined)
          : Text(symbol.characters.first),
    );
  }
}
