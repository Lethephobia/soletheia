import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'token_avatar_view_model.dart';

class TokenAvatar extends ConsumerWidget {
  const TokenAvatar(this.info, {super.key, this.fallback});

  final TokenDisplayInfo info;
  final Widget? fallback;
  static const radius = 18.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uri = info.image;
    final logo = uri == null
        ? null
        : ref.watch(
            tokenAvatarViewModelProvider(
              uri,
              cacheWidth: (radius * 2 * MediaQuery.devicePixelRatioOf(context))
                  .ceil(),
            ),
          );
    if (fallback case final placeholder?) {
      if (logo == null) return placeholder;
      return ClipOval(
        child: Image(
          image: logo,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, _) {
            return frame == null ? placeholder : child;
          },
          errorBuilder: (context, error, stackTrace) => placeholder,
        ),
      );
    }
    final symbol = info.symbol?.value ?? '';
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
