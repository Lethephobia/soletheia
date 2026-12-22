import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'scan_camera.dart';

class ScanView extends StatelessWidget {
  const ScanView({super.key, this.addressOnly = false});

  final bool addressOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(addressOnly ? l10n.scanAddressTitle : l10n.scanTitle),
      ),
      body: SizedBox.expand(child: ScanCamera(addressOnly: addressOnly)),
    );
  }
}
