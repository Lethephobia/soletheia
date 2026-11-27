import 'package:material_ui/material_ui.dart';

import '../button_group.dart';
import '../l10n.dart';

class TokenBalanceActions extends StatelessWidget {
  const TokenBalanceActions({super.key, required this.asset, this.onReceive});

  final String asset;
  final VoidCallback? onReceive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void showPreview(String message) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return StandardButtonGroup(
      actions: [
        if (onReceive case final receive?)
          (onPressed: receive, icon: Icons.qr_code, label: l10n.receiveTitle),
        (
          onPressed: () => showPreview(l10n.tokenSendPreview(asset)),
          icon: Icons.north_east,
          label: l10n.tokenSend,
        ),
        (
          onPressed: () => showPreview(l10n.tokenSwapPreview(asset)),
          icon: Icons.swap_horiz,
          label: l10n.tokenSwap,
        ),
      ],
    );
  }
}
