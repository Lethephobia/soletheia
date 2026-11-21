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
    final symbol = info.symbol?.value;
    final title = tokenDisplayName(mint.address, info);
    final l10n = AppLocalizations.of(context);
    final program = tokenProgramLabel(l10n, mint.program);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SelectionArea(
          child: ListTile(
            selected: selected,
            selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
            leading: TokenAvatar(info),
            title: Tooltip(
              triggerMode: TooltipTriggerMode.manual,
              message: title,
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            subtitle: Text(
              symbol == null || symbol.isEmpty
                  ? program
                  : l10n.tokenSymbolAndProgram(symbol, program),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * .4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(token.totalAmount.toDecimalString(mint.decimals)),
              ),
            ),
            onTap: onTap,
          ),
        );
      },
    );
  }
}
