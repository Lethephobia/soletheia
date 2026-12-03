import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_list_tile.dart';
import '../l10n.dart';
import 'token_detail_field.dart';

class TokenAuthorityField extends StatelessWidget {
  const TokenAuthorityField({
    super.key,
    required this.label,
    required this.authority,
  });

  final String label;
  final AccountAddress? authority;

  @override
  Widget build(BuildContext context) {
    final address = authority;
    return TokenDetailField(
      label: label,
      value: address == null
          ? Text(AppLocalizations.of(context).tokenNoAuthority)
          : AccountListTile(address: address),
    );
  }
}
