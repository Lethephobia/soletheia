import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';

class ReceiveModeFab extends StatelessWidget {
  const ReceiveModeFab({
    super.key,
    required this.showsAddress,
    required this.onPressed,
  });

  final bool showsAddress;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = Icon(
      showsAddress ? Icons.photo_camera_outlined : Icons.qr_code,
    );
    final tooltip = showsAddress
        ? l10n.receiveScanTooltip
        : l10n.receiveMyAddressTooltip;
    if (Bp.of(context).isAtLeast(Bp.medium)) {
      return FloatingActionButton.extended(
        icon: icon,
        label: Text(
          showsAddress ? l10n.receiveScanLabel : l10n.receiveMyAddressLabel,
        ),
        tooltip: tooltip,
        onPressed: onPressed,
      );
    }
    return FloatingActionButton(
      tooltip: tooltip,
      onPressed: onPressed,
      child: icon,
    );
  }
}
