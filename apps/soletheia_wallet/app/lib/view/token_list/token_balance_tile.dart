import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';

class TokenBalanceTile extends StatelessWidget {
  const TokenBalanceTile({
    super.key,
    required this.token,
    required this.info,
    required this.selected,
    required this.onTap,
  });

  final TokenHolding token;
  final TokenDisplayInfo info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mint = token.mintAccount;
    final symbol = info.symbol?.value.trim() ?? '';
    final amount = token.totalAmount.toDecimalString(mint.decimals);
    final l10n = AppLocalizations.of(context);
    final subtitle = tokenDisplayName(mint.address, info);
    return SelectionArea(
      child: ListTile(
        selected: selected,
        selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
        leading: TokenAvatar(info),
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Text(
            symbol.isEmpty
                ? amount
                : l10n.tokenAmountWithSymbol(amount, symbol),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        subtitle: Tooltip(
          triggerMode: TooltipTriggerMode.manual,
          message: subtitle,
          child: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        onTap: onTap,
      ),
    );
  }
}
