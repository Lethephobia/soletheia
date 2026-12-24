import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/wallet_account_list.dart';
import '../vanity_search.dart';
import 'wallet_account_list_view_model.dart';
import 'wallet_account_switch_status.dart';

class VanitySearchTile extends ConsumerWidget {
  const VanitySearchTile({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      vanitySearchViewModelProvider.select((s) => s.backgroundSearch?.progress),
    );
    if (progress == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final selecting = ref.watch(
      walletAccountListViewModelProvider.select(
        (state) => state.status == WalletAccountSwitchStatus.selecting,
      ),
    );
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        selected: selected,
        selectedColor: colors.onSecondaryContainer,
        selectedTileColor: colors.secondaryContainer,
        leading: const SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        title: Text(l10n.walletAccountListVanitySearch),
        subtitle: Text(
          l10n.mnemonicWalletAccountCreationVanityProgress(
            progress.attempts,
            progress.elapsed.inSeconds,
          ),
        ),
        onTap: selecting
            ? null
            : () {
                if (selected) return;
                ref
                    .read(walletAccountListViewModelProvider.notifier)
                    .clearSelection();
                const VanitySearchRoute().open(context);
              },
      ),
    );
  }
}
