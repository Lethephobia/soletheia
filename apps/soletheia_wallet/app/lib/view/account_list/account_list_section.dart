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
    required this.entries,
    this.selectedMnemonicId,
  });
  final String title;
  final List<AccountListEntry> entries;
  final String? selectedMnemonicId;
  static const _outerRadius = Radius.circular(16);
  static const _innerRadius = Radius.circular(4);
  static const _headingPadding = EdgeInsets.fromLTRB(16, 16, 16, 8);
  static const _tileSpacing = 2.0;

  @override
  Widget build(BuildContext context) {
    final isTwoPane = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final l10n = AppLocalizations.of(context);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: AccountPaneBody(
            child: Padding(
              padding: _headingPadding,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
          ),
        ),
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
            final colors = Theme.of(context).colorScheme;
            final tile = AccountListTile(
              key: ValueKey(address),
              account: account,
              supportingText: mnemonicId == null
                  ? null
                  : l10n.accountListMnemonicCount(entry.accounts.length),
              groupId: mnemonicId,
              isOpen: mnemonicId != null && mnemonicId == selectedMnemonicId,
              color: isTwoPane
                  ? colors.surfaceContainerLow
                  : colors.surfaceContainer,
              borderRadius: BorderRadius.vertical(
                top: index == 0 ? _outerRadius : _innerRadius,
                bottom: index == entries.length - 1
                    ? _outerRadius
                    : _innerRadius,
              ),
            );
            return AccountPaneBody(child: tile);
          },
        ),
      ],
    );
  }
}
