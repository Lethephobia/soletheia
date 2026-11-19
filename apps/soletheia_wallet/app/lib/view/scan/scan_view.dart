import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../../routing/token_list.dart';
import '../receive/receive_mode_fab.dart';
import 'scan_camera.dart';

class ScanView extends StatelessWidget {
  const ScanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).scanTitle)),
      floatingActionButton: ReceiveModeFab(
        showsAddress: false,
        onPressed: () {
          context.go(
            '${const TokenListRoute().location}/${const ReceiveRoute().subLocation}',
          );
        },
      ),
      body: const SizedBox.expand(child: ScanCamera()),
    );
  }
}
