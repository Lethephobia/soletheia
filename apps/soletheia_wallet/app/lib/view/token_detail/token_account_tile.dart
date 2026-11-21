import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TokenAccountTile extends StatelessWidget {
  const TokenAccountTile({
    super.key,
    required this.account,
    required this.decimals,
  });

  final TokenAccount account;
  final TokenDecimals decimals;

  @override
  Widget build(BuildContext context) {
    final address = base58.encode(account.address.value.bytes);
    return ListTile(
      title: Tooltip(
        triggerMode: TooltipTriggerMode.manual,
        message: address,
        child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      subtitle: account.isAssociated
          ? Text(AppLocalizations.of(context).tokenAta)
          : null,
      trailing: Text(account.amount.toDecimalString(decimals)),
    );
  }
}
