import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'token_balances.dart';
import 'token_display_info_query.dart';
import 'token_display_infos.dart';

class TokenBalancesBuilder extends ConsumerWidget {
  const TokenBalancesBuilder({
    super.key,
    required this.builder,
    this.showStatus = true,
  });

  final Widget Function(
    Cluster cluster,
    Lamports lamports,
    List<TokenHolding> tokens,
    Map<MintAccountAddress, TokenDisplayInfo> displayInfos,
  )
  builder;
  final bool showStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tokenBalancesProvider);
    if (state case AsyncData(value: final balances?)) {
      final mints = {for (final token in balances.tokens) token.mintAccount};
      final query = TokenDisplayInfoQuery(balances.cluster, mints);
      final infos = mints.isEmpty
          ? const <MintAccountAddress, TokenDisplayInfo>{}
          : ref.watch(tokenDisplayInfosProvider(query)).value;
      final content = builder(
        balances.cluster,
        balances.lamports,
        balances.tokens,
        infos ??
            {
              for (final mint in mints)
                mint.address: TokenDisplayInfo(
                  name: mint.metadata?.name,
                  symbol: mint.metadata?.symbol,
                ),
            },
      );
      if (!showStatus) return content;
      return Column(
        children: [
          if (balances.hasRefreshError)
            Row(
              children: [
                Expanded(child: Text(l10n.tokenRefreshError)),
                TextButton(
                  onPressed: ref.read(tokenBalancesProvider.notifier).retry,
                  child: Text(l10n.tokenRetry),
                ),
              ],
            ),
          Expanded(child: content),
        ],
      );
    }
    return switch (state) {
      _ when !showStatus => const SizedBox.shrink(),
      AsyncError() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.tokenLoadError),
            TextButton(
              onPressed: ref.read(tokenBalancesProvider.notifier).retry,
              child: Text(l10n.tokenRetry),
            ),
          ],
        ),
      ),
      AsyncData() => Center(child: Text(l10n.tokenNoAccount)),
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
    };
  }
}
