import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class SolBalanceActions extends StatelessWidget {
  const SolBalanceActions({super.key});

  static const _spacing = 8.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void showPreview(String message) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return OverflowBar(
      alignment: MainAxisAlignment.start,
      spacing: _spacing,
      overflowSpacing: _spacing,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => showPreview(l10n.solSendPreview),
          icon: const Icon(Icons.north_east),
          label: Text(l10n.solSend),
        ),
        FilledButton.tonalIcon(
          onPressed: () => showPreview(l10n.solSwapPreview),
          icon: const Icon(Icons.swap_horiz),
          label: Text(l10n.solSwap),
        ),
      ],
    );
  }
}
