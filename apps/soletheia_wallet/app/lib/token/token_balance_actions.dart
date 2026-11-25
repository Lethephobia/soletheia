import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class TokenBalanceActions extends StatelessWidget {
  const TokenBalanceActions({super.key, required this.asset, this.onReceive});

  final String asset;
  final VoidCallback? onReceive;

  static const _spacing = 8.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void showPreview(String message) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return Wrap(
      spacing: _spacing,
      runSpacing: _spacing,
      children: [
        if (onReceive != null)
          FilledButton.tonalIcon(
            onPressed: onReceive,
            icon: const Icon(Icons.qr_code),
            label: Text(l10n.receiveTitle),
          ),
        FilledButton.tonalIcon(
          onPressed: () => showPreview(l10n.tokenSendPreview(asset)),
          icon: const Icon(Icons.north_east),
          label: Text(l10n.tokenSend),
        ),
        FilledButton.tonalIcon(
          onPressed: () => showPreview(l10n.tokenSwapPreview(asset)),
          icon: const Icon(Icons.swap_horiz),
          label: Text(l10n.tokenSwap),
        ),
      ],
    );
  }
}
