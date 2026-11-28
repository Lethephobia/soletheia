import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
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
    final state = ref.watch(tokenListViewModelProvider);
    if (state case AsyncData(value: final balances?)) {
      final content = builder(balances);
      if (!showStatus) return content;
      final warning = Row(
        children: [
          Expanded(child: Text(l10n.tokenRefreshError)),
          TextButton(
            onPressed: ref.read(tokenListViewModelProvider.notifier).retry,
            child: Text(l10n.tokenRetry),
          ),
        ],
      );
      if (_isSliver) {
        return SliverMainAxisGroup(
          slivers: [
            if (balances.hasRefreshError) SliverToBoxAdapter(child: warning),
            content,
          ],
        );
      }
      return Column(
        children: [
          if (balances.hasRefreshError) warning,
          Expanded(child: content),
        ],
      );
    }
    final status = switch (state) {
      _ when !showStatus => const SizedBox.shrink(),
      AsyncError() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.tokenLoadError),
            TextButton(
              onPressed: ref.read(tokenListViewModelProvider.notifier).retry,
              child: Text(l10n.tokenRetry),
            ),
          ],
        ),
      ),
      AsyncData() => Center(child: Text(l10n.tokenNoAccount)),
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
    };
    return _isSliver
        ? SliverFillRemaining(hasScrollBody: false, child: status)
        : status;
  }
}
