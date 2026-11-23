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
    final l10n = AppLocalizations.of(context);
    final name = tokenDisplayName(token.mintAccount.address, info);
    return SelectionArea(
      child: ListTile(
        selected: selected,
        selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
        leading: TokenAvatar(info),
        title: Tooltip(
          triggerMode: TooltipTriggerMode.manual,
          message: name,
          child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        subtitle: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Text(
            tokenAmountLabel(l10n, token, info),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
