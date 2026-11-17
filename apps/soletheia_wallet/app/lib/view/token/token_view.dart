import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import 'token_balance_tile.dart';
import 'token_view_model.dart';

class TokenView extends ConsumerWidget {
  const TokenView({super.key});

  static const _padding = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tokenViewModelProvider);
    return Scaffold(
      appBar: AppBar(
        actions: const [AccountMenuButton()],
        title: Text(l10n.tokenTitle),
      ),
      body: SafeArea(
        child: switch (state) {
          AsyncValue(isLoading: true) => const Center(
            child: CircularProgressIndicator(),
          ),
          AsyncError() => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.tokenLoadError),
                TextButton(
                  onPressed: () =>
                      ref.read(tokenViewModelProvider.notifier).retry(),
                  child: Text(l10n.tokenRetry),
                ),
              ],
            ),
          ),
          AsyncData(value: final balances?) => ListView.builder(
            padding: const EdgeInsets.all(_padding),
            itemCount:
                2 + (balances.tokens.isEmpty ? 1 : balances.tokens.length),
            itemBuilder: (context, index) {
              if (index == 0) {
                return TokenBalanceTile.sol(balances.lamports.toSol());
              }
              if (index == 1) {
                return Padding(
                  padding: const EdgeInsets.all(_padding),
                  child: Text(
                    l10n.tokenSplHeading,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                );
              }
              if (balances.tokens.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _padding),
                  child: Text(l10n.tokenSplEmpty),
                );
              }
              return TokenBalanceTile.mint(balances.tokens[index - 2]);
            },
          ),
          AsyncData() => Center(child: Text(l10n.tokenNoAccount)),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
