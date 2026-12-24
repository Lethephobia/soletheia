import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_address_avatar.dart';
import '../nft/nft_account_artwork.dart';
import 'token_avatar.dart';

class TokenAccountAvatar extends StatelessWidget {
  const TokenAccountAvatar({
    super.key,
    required this.owner,
    required this.info,
    this.isNonFungible = false,
  });

  static const _size = TokenAvatar.radius * 2;
  static const _baseSize = 30.0;
  static const _badgeSize = 20.0;
  static const _borderWidth = 2.0;

  final AccountAddress owner;
  final TokenDisplayInfo info;
  final bool isNonFungible;

  @override
  Widget build(BuildContext context) {
    final background =
        CardTheme.of(context).color ??
        Theme.of(context).colorScheme.surfaceContainerLow;
    final avatar = AccountAddressAvatar(address: owner, radius: _baseSize / 2);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          alignment: Alignment.topLeft,
          children: [
            if (isNonFungible)
              NftAccountArtwork.thumbnail(info.image, size: _baseSize)
            else
              avatar,
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: _badgeSize,
                height: _badgeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: background,
                    width: _borderWidth,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
                child: FittedBox(
                  child: isNonFungible ? avatar : TokenAvatar(info),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
