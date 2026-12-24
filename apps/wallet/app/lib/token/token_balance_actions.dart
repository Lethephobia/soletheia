import 'package:material_ui/material_ui.dart';

import '../button_group.dart';
import '../l10n.dart';

class TokenBalanceActions extends StatelessWidget {
  const TokenBalanceActions({
    super.key,
    required this.asset,
    required this.onSend,
    required this.onReceive,
    this.onBurn,
  });

  final String asset;
  final VoidCallback onSend;
  final VoidCallback? onReceive;
  final VoidCallback? onBurn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StandardButtonGroup(
      actions: [
        (
          onPressed: onReceive,
          icon: Icons.south_west,
          label: l10n.receiveTitle,
        ),
        (
          onPressed: onSend,
          icon: Icons.north_east,
          label: l10n.tokenSend,
        ),
        (
          onPressed: () {
            ScaffoldMessenger.of(context)
              ..removeCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(l10n.tokenSwapPreview(asset))),
              );
          },
          icon: Icons.swap_horiz,
          label: l10n.tokenSwap,
        ),
        if (onBurn != null)
          (
            onPressed: onBurn,
            icon: Icons.local_fire_department_outlined,
            label: l10n.tokenBurn,
          ),
      ],
    );
  }
}
