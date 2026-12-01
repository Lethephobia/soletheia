import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'token_detail_address_field.dart';
import 'token_detail_field.dart';

class TokenAuthorityField extends StatelessWidget {
  const TokenAuthorityField({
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
      return TokenDetailAddressField(
        label: label,
        address: address,
        copyTooltip: copyTooltip,
        copiedMessage: copiedMessage,
      );
    }
    return TokenDetailField(
      label: label,
      value: Text(AppLocalizations.of(context).tokenNoAuthority),
    );
  }
}
