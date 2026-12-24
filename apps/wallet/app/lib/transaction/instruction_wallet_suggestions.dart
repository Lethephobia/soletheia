import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'instruction_suggestions.dart';
import 'instruction_wallet_tile.dart';

class InstructionWalletSuggestions extends StatelessWidget {
  const InstructionWalletSuggestions({
    super.key,
    required this.anchor,
    required this.planned,
    required this.plannedSupportingText,
    required this.recent,
    required this.accounts,
    required this.retrying,
    required this.highlighted,
    required this.highlightKey,
    required this.onSelected,
    required this.onOpenMenu,
    required this.onRemove,
  });

  final Rect anchor;
  final List<AccountAddress> planned;
  final String? plannedSupportingText;
  final List<AccountAddress> recent;
  final List<AccountAddress> accounts;
  final bool retrying;
  final AccountAddress? highlighted;
  final GlobalKey highlightKey;
  final ValueChanged<AccountAddress> onSelected;
  final void Function(AccountAddress, Offset) onOpenMenu;
  final ValueChanged<AccountAddress> onRemove;

  @override
  Widget build(BuildContext context) {
    if (planned.isEmpty && recent.isEmpty && accounts.isEmpty && !retrying) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (retrying)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: CircularProgressIndicator(
                semanticsLabel: l10n.instructionWalletLoading,
              ),
            ),
          ),
        for (final (label, addresses, history, supportingText) in [
          (
            l10n.transferCheckedInstructionPlanned,
            planned,
            false,
            plannedSupportingText,
          ),
          (l10n.instructionWalletRecent, recent, true, null),
          (l10n.instructionWalletMyAccounts, accounts, false, null),
        ])
          if (addresses.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Semantics(
                header: true,
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            for (final address in addresses)
              InstructionWalletTile(
                key: address == highlighted ? highlightKey : ValueKey(address),
                address: address,
                supportingText: supportingText,
                highlighted: address == highlighted,
                onSelected: onSelected,
                onOpenMenu: history ? onOpenMenu : null,
                onRemove: history ? onRemove : null,
              ),
          ],
      ],
    );
    return InstructionSuggestions(anchor: anchor, child: content);
  }
}
