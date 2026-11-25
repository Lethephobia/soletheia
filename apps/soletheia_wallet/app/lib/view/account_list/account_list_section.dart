import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import 'account_list_entry.dart';
import 'account_list_tile.dart';

class AccountListSection extends StatelessWidget {
  const AccountListSection({
    super.key,
    required this.title,
    required this.action,
    required this.entries,
    this.selectedMnemonicId,
  });
  final String title;
  final Widget action;
  final List<AccountListEntry> entries;
  final String? selectedMnemonicId;
  static const _outerRadius = Radius.circular(16);
  static const _headingPadding = EdgeInsetsDirectional.only(start: 16, end: 4);
  static const _emptyRowPadding = EdgeInsets.all(16);
  static const _sectionSpacing = 16.0;
  static const _tileSpacing = 2.0;

  @override
  Widget build(BuildContext context) {
    final isTwoPane = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final theme = Theme.of(context);
    final surface = isTwoPane
        ? theme.colorScheme.surfaceContainerLow
        : theme.colorScheme.surfaceContainer;
    final l10n = AppLocalizations.of(context);
    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: _sectionSpacing)),
        PinnedHeaderSliver(
          child: AccountPaneBody(
            child: ColoredBox(
              color: theme.scaffoldBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.only(bottom: _tileSpacing),
                child: Material(
                  color: surface,
                  borderRadius: const BorderRadius.vertical(top: _outerRadius),
                  child: Padding(
                    padding: _headingPadding,
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                        ),
                        action,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (entries.isEmpty)
          SliverToBoxAdapter(
            child: AccountPaneBody(
              child: Material(
                color: surface,
                borderRadius: const BorderRadius.vertical(bottom: _outerRadius),
                child: Padding(
                  padding: _emptyRowPadding,
                  child: Text(
                    l10n.accountListSectionEmpty,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          )
        else
          SliverList.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: _tileSpacing),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final account = entry.representative;
              final address = base58.encode(account.address.bytes);
              final derivation = account.mnemonicDerivation;
              final mnemonicId = derivation == null
                  ? null
                  : base58.encode(derivation.mnemonicId.bytes);
              final tile = AccountListTile(
                key: ValueKey(address),
                account: account,
                supportingText: mnemonicId == null
                    ? null
                    : l10n.accountListMnemonicCount(entry.accounts.length),
                groupId: mnemonicId,
                isOpen: mnemonicId != null && mnemonicId == selectedMnemonicId,
                color: surface,
                borderRadius: BorderRadius.vertical(
                  bottom: index == entries.length - 1
                      ? _outerRadius
                      : Radius.zero,
                ),
              );
              return AccountPaneBody(child: tile);
            },
          ),
      ],
    );
  }
}
