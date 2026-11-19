import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'token_offchain_metadata.dart';

class TokenAvatar extends ConsumerWidget {
  const TokenAvatar(this.mint, {super.key});

  final MintAccount mint;
  static const radius = 18.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uri = mint.metadata?.uri;
    final image = uri == null
        ? null
        : ref.watch(tokenOffchainMetadataProvider(uri)).value?.image?.value;
    final symbol = mint.metadata?.symbol.value ?? '';
    final logo =
        image != null && (image.isScheme('https') || image.isScheme('http'))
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
