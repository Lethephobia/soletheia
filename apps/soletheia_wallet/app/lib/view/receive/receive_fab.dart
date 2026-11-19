import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';

class ReceiveFab extends StatelessWidget {
  const ReceiveFab({super.key, required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).receiveTitle;
    void open() => const ReceiveRoute().goRelative(context);
    const icon = Icon(Icons.qr_code);
    if (extended) {
      return FloatingActionButton.extended(
        heroTag: null,
        tooltip: label,
        onPressed: open,
        icon: icon,
        label: Text(label),
      );
    }
    return FloatingActionButton(
      heroTag: null,
      tooltip: label,
      onPressed: open,
      child: icon,
    );
  }
}
