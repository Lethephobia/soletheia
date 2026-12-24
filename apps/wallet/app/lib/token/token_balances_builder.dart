import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../shell/account_tokens.dart';
import '../view/token_list/token_list_view_model.dart';
import '../view/token_list/token_list_view_state.dart';

class TokenBalancesBuilder extends ConsumerWidget {
  const TokenBalancesBuilder({
    super.key,
    required this.builder,
    this.showStatus = true,
  }) : _isSliver = false;

  const TokenBalancesBuilder.sliver({
    super.key,
    required this.builder,
    this.showStatus = true,
  }) : _isSliver = true;

  final bool _isSliver;

  final Widget Function(TokenListViewState balances) builder;
  final bool showStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(
      tokenListViewModelProvider(owner: AccountTokensShell.addressOf(context)),
    );
    if (state case AsyncData(value: final balances?)) {
      final content = builder(balances);
      if (!showStatus) return content;
      final progress = LinearProgressIndicator(
        semanticsLabel: l10n.tokenBalancesRefreshing,
      );
      if (_isSliver) {
        return SliverMainAxisGroup(
          slivers: [
            if (balances.isRetrying) SliverToBoxAdapter(child: progress),
            content,
          ],
        );
      }
      return Column(
        children: [
          if (balances.isRetrying) progress,
          Expanded(child: content),
        ],
      );
    }
    if (!showStatus) {
      return _isSliver ? const SliverToBoxAdapter() : const SizedBox.shrink();
    }
    final status = switch (state) {
      AsyncData() => Center(child: Text(l10n.tokenNoAccount)),
      AsyncError() || AsyncLoading() => Center(
        child: CircularProgressIndicator(
          semanticsLabel: l10n.tokenBalancesLoading,
        ),
      ),
    };
    if (!_isSliver) return status;
    return SliverFillRemaining(hasScrollBody: false, child: status);
  }
}
