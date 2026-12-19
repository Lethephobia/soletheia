import 'dart:math' as math;

import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'transfer_sol_destination_tile.dart';

class TransferSolDestinationSuggestions extends StatelessWidget {
  const TransferSolDestinationSuggestions({
    super.key,
    required this.anchor,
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
    if (recent.isEmpty && accounts.isEmpty && !retrying) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Dialog and SafeArea can consume the keyboard and system insets.
    final media = MediaQueryData.fromView(View.of(context));
    final above = anchor.top - media.viewPadding.top;
    final below =
        media.size.height -
        math.max(media.viewInsets.bottom, media.viewPadding.bottom) -
        anchor.bottom;
    final opensUp = below < 240 && above > below;
    final height = math.min(320.0, (opensUp ? above : below) - 4);
    if (height <= 0) return const SizedBox.shrink();
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (retrying)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: CircularProgressIndicator(
                semanticsLabel: l10n.transferSolDestinationLoading,
              ),
            ),
          ),
        for (final (label, addresses, history) in [
          (l10n.transferSolDestinationRecent, recent, true),
          (
            l10n.transferSolDestinationMyAccounts,
            accounts,
            false,
          ),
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
              TransferSolDestinationTile(
                key: address == highlighted ? highlightKey : ValueKey(address),
                address: address,
                highlighted: address == highlighted,
                onSelected: onSelected,
                onOpenMenu: history ? onOpenMenu : null,
                onRemove: history ? onRemove : null,
              ),
          ],
      ],
    );
    return Stack(
      children: [
        Positioned(
          left: anchor.left,
          top: opensUp ? null : anchor.bottom + 4,
          bottom: opensUp ? media.size.height - anchor.top + 4 : null,
          width: anchor.width,
          child: TextFieldTapRegion(
            child: ExcludeFocus(
              child: Material(
                elevation: 3,
                color: theme.colorScheme.surfaceContainerLow,
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: height),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.all(4),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
