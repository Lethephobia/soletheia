import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'receive_address.dart';
import 'receive_content.dart';

class ReceiveView extends StatelessWidget {
  const ReceiveView({super.key, this.tokenAccount});

  final String? tokenAccount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).receiveTitle)),
      body: ReceiveContent(child: ReceiveAddress(tokenAccount: tokenAccount)),
    );
  }
}
