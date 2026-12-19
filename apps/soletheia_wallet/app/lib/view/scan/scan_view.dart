import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../../routing/token_list.dart';
import '../receive/receive_mode_fab.dart';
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
      floatingActionButton: addressOnly
          ? null
          : ReceiveModeFab(
              showsAddress: false,
              onPressed: () {
                context.go(
                  '${const TokenListRoute().location}/${const ReceiveRoute().subLocation}',
                );
              },
            ),
      body: SizedBox.expand(child: ScanCamera(addressOnly: addressOnly)),
    );
  }
}
