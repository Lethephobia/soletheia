import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_address_avatar.dart';
import 'token_avatar.dart';

class TokenAccountAvatar extends StatelessWidget {
  const TokenAccountAvatar({
    super.key,
    required this.owner,
    required this.info,
  });

  static const _size = TokenAvatar.radius * 2;
  static const _ownerRadius = 15.0;
  static const _mintSize = 20.0;
  static const _borderWidth = 2.0;

  final AccountAddress owner;
  final TokenDisplayInfo info;

  @override
  Widget build(BuildContext context) {
    final background =
        CardTheme.of(context).color ??
        Theme.of(context).colorScheme.surfaceContainerLow;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          alignment: Alignment.topLeft,
          children: [
            AccountAddressAvatar(address: owner, radius: _ownerRadius),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: _mintSize,
                height: _mintSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: background,
                    width: _borderWidth,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
                child: FittedBox(child: TokenAvatar(info)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
