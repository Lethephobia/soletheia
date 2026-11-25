import 'package:application/account.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'mint_detail_address_field.dart';
import 'mint_detail_field.dart';

class MintDetailAuthorityField extends StatelessWidget {
  const MintDetailAuthorityField({
    super.key,
    required this.label,
    required this.authority,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  final String label;
  final AccountAddress? authority;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    if (authority case final address?) {
      return MintDetailAddressField(
        label: label,
        address: base58.encode(address.bytes),
        copyTooltip: copyTooltip,
        copiedMessage: copiedMessage,
      );
    }
    return MintDetailField(
      label: label,
      value: Text(AppLocalizations.of(context).mintDetailNoAuthority),
    );
  }
}
