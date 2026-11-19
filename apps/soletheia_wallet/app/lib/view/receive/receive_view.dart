import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import 'receive_address.dart';
import 'receive_content.dart';
import 'receive_mode_fab.dart';

class ReceiveView extends StatelessWidget {
  const ReceiveView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).receiveTitle)),
      floatingActionButton: ReceiveModeFab(
        showsAddress: true,
        onPressed: () => const ScanRoute().go(context),
      ),
      body: const ReceiveContent(child: ReceiveAddress()),
    );
  }
}
