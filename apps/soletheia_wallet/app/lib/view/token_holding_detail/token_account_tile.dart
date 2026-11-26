import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TokenAccountTile extends StatelessWidget {
  const TokenAccountTile({
    super.key,
    required this.account,
    required this.decimals,
    required this.isLast,
  });

  static const _outerCorner = Radius.circular(16);

  final bool isLast;
  final TokenAccount account;
  final TokenDecimals decimals;

  @override
  Widget build(BuildContext context) {
    final address = base58.encode(account.address.value.bytes);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.vertical(
        bottom: isLast ? _outerCorner : Radius.zero,
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Tooltip(
          triggerMode: TooltipTriggerMode.manual,
          message: address,
          child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        subtitle: account.isAssociated
            ? Text(AppLocalizations.of(context).tokenAta)
            : null,
        trailing: Text(account.amount.toDecimalString(decimals)),
      ),
    );
  }
}
