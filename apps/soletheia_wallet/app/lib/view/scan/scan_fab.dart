import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';

class ScanFab extends StatelessWidget {
  const ScanFab({super.key, required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void open() {
      const ScanRoute().push<void>(context);
    }

    const icon = Icon(Icons.qr_code_scanner);
    if (extended) {
      return FloatingActionButton.extended(
        heroTag: null,
        elevation: 0,
        tooltip: l10n.scanFabTooltip,
        onPressed: open,
        icon: icon,
        label: Text(l10n.scanFabLabel),
      );
    }
    return FloatingActionButton(
      heroTag: null,
      elevation: Bp.of(context).isAtLeast(Bp.medium) ? 0 : null,
      tooltip: l10n.scanFabTooltip,
      onPressed: open,
      child: icon,
    );
  }
}
