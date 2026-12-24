import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';

class MetadataAccountTile extends StatelessWidget {
  const MetadataAccountTile({
    super.key,
    required this.mint,
    required this.address,
  });

  final MintAccountAddress mint;
  final AccountAddress address;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (address == mint.value) return Text(l10n.mintExtensionSelfPointer);
    return AccountListTile(address: address);
  }
}
