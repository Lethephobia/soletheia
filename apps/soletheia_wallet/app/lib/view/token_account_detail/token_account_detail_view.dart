import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'token_account_detail.dart';
import 'token_account_detail_view_model.dart';

class TokenAccountDetailView extends ConsumerWidget {
  const TokenAccountDetailView({
    super.key,
    required this.mint,
    required this.tokenAccountAddress,
  });

  final String mint;
  final String tokenAccountAddress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(
      tokenAccountDetailViewModelProvider(mint, tokenAccountAddress),
    );
    return TokenDetailScaffold(
      mint: mint,
      title: l10n.tokenAccountDetailTitle,
      sliverBuilder: (holding, info) {
        if (account != null) {
          return TokenAccountDetail(
            account: account,
            decimals: holding.mintAccount.decimals,
            symbol: info.symbol,
          );
        }
        return SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text(l10n.tokenAccountDetailUnavailable)),
        );
      },
    );
  }
}
