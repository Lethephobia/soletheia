import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'token_avatar.dart';
import 'token_avatar_view_model.dart';

class TokenAccountAvatar extends ConsumerWidget {
  const TokenAccountAvatar({super.key, required this.image});

  static const _size = TokenAvatar.radius * 2;
  static const _wallet = Icons.account_balance_wallet_outlined;
  static const _fallback = CircleAvatar(
    radius: TokenAvatar.radius,
    child: Icon(_wallet),
  );

  final TokenImageUri? image;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uri = image;
    if (uri == null) return _fallback;
    final logo = ref.watch(
      tokenAvatarViewModelProvider(
        uri,
        cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      ),
    );
    if (logo == null) return _fallback;
    final colors = Theme.of(context).colorScheme;
    return Image(
      image: logo,
      width: _size,
      height: _size,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => _fallback,
      frameBuilder: (context, child, frame, _) {
        if (frame == null) return _fallback;
        return Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: TokenAvatar.radius,
              child: ClipOval(child: child),
            ),
            CircleAvatar(
              radius: 8,
              backgroundColor: colors.secondaryContainer,
              foregroundColor: colors.onSecondaryContainer,
              child: const Icon(_wallet, size: 12),
            ),
          ],
        );
      },
    );
  }
}
