import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../token.dart';

class TokenBalanceTile extends StatelessWidget {
  const TokenBalanceTile({
    super.key,
    required this.token,
    required this.info,
    required this.selected,
    required this.onTap,
  });

  final FungibleTokenHolding token;
  final TokenDisplayInfo info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = tokenDisplayName(token.mintAccount.address, info);
    final subtitle = Text(name, maxLines: 1, overflow: TextOverflow.ellipsis);
    return SelectionArea(
      child: ListTile(
        selected: selected,
        selectedTileColor: colors.secondaryContainer,
        selectedColor: colors.onSecondaryContainer,
        leading: TokenAvatar(info),
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: TokenAmountLabel(
            amount: token.totalAmount.toDecimalString(
              token.mintAccount.decimals,
            ),
            symbol: info.symbol,
            maxLines: 1,
            symbolStyle: theme.textTheme.bodySmall?.copyWith(
              color: selected
                  ? colors.onSecondaryContainer
                  : colors.onSurfaceVariant,
            ),
          ),
        ),
        subtitle: name == token.mintAccount.address.value.toBase58()
            ? subtitle
            : Tooltip(
                triggerMode: TooltipTriggerMode.manual,
                message: name,
                child: subtitle,
              ),
        onTap: onTap,
      ),
    );
  }
}
