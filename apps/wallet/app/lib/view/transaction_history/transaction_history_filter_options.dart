import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../token/token_account_avatar.dart';
import 'transaction_history_filter_option.dart';
import 'transaction_history_filter_view_model.dart';
import 'transaction_history_mint_view_model.dart';
import 'transaction_history_token_accounts_view_model.dart';

class TransactionHistoryFilterOptions extends ConsumerWidget {
  const TransactionHistoryFilterOptions({super.key, required this.onSelected});

  final ValueChanged<TokenAccount?> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionHistoryFilterViewModelProvider);
    if (filter == null) return const SizedBox.shrink();
    final result = ref.watch(transactionHistoryTokenAccountsViewModelProvider);
    final (accounts, loading) = switch (result) {
      AsyncData(:final value) => (value, false),
      AsyncError(value: final previous?) => (previous, true),
      AsyncError() || AsyncLoading() => (const <TokenAccount>[], true),
    };
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final infos = {
      for (final mint in accounts.map((account) => account.mint).toSet())
        mint: ref.watch(transactionHistoryMintViewModelProvider(mint)),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TransactionHistoryFilterOption(
          avatar: AccountAddressAvatar(address: filter.owner, radius: 18),
          address: filter.owner,
          selected: filter.token == null,
          onPressed: () => onSelected(null),
        ),
        if (accounts.isNotEmpty || loading)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              l10n.transactionHistoryFilterTokens,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final account in accounts)
          TransactionHistoryFilterOption(
            avatar: TokenAccountAvatar(
              owner: account.owner,
              info: infos[account.mint]!,
            ),
            address: account.address.value,
            supportingText:
                infos[account.mint]?.name?.value ??
                infos[account.mint]?.symbol?.value ??
                l10n.transactionHistoryFilterToken,
            selected: filter.token?.address == account.address,
            onPressed: () => onSelected(account),
          ),
        if (loading)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  semanticsLabel: l10n.transactionHistoryFilterLoading,
                  strokeWidth: 3,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
