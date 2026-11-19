import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import 'token_detail.dart';
import 'token_list.dart';
import 'token_view_model.dart';

class TokenView extends ConsumerWidget {
  const TokenView({super.key, this.selectedMint});

  final String? selectedMint;
  static const _padding = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tokenViewModelProvider);
    final wide = Bp.of(context).isAtLeast(Bp.expanded);
    final detailOnly = !wide && selectedMint != null;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: detailOnly,
        actions: const [AccountMenuButton()],
        title: Text(detailOnly ? l10n.tokenDetailsTitle : l10n.tokenTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, _padding),
          child: switch (state) {
            AsyncData(value: final balances?) => Builder(
              builder: (context) {
                String address(TokenHolding token) {
                  return base58.encode(token.mintAccount.address.value.bytes);
                }

                final tokens = balances.tokens;
                final selected = selectedMint == null
                    ? (wide ? tokens.firstOrNull : null)
                    : tokens
                          .where((t) => address(t) == selectedMint)
                          .firstOrNull;
                final detail = selected == null
                    ? Center(
                        child: Text(
                          tokens.isEmpty
                              ? l10n.tokenSplEmpty
                              : l10n.tokenMissingHolding,
                        ),
                      )
                    : TokenDetail(selected);
                if (detailOnly) return detail;
                final list = TokenList(
                  lamports: balances.lamports,
                  tokens: tokens,
                  selected: wide ? selected?.mintAccount.address : null,
                );
                if (!wide) return list;
                return Row(
                  children: [
                    Expanded(flex: 46, child: list),
                    const SizedBox(width: _padding),
                    Expanded(
                      flex: 54,
                      child: tokens.isEmpty && selectedMint == null
                          ? const SizedBox.shrink()
                          : detail,
                    ),
                  ],
                );
              },
            ),
            AsyncError() => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.tokenLoadError),
                  TextButton(
                    onPressed: ref.read(tokenViewModelProvider.notifier).retry,
                    child: Text(l10n.tokenRetry),
                  ),
                ],
              ),
            ),
            AsyncData() => Center(child: Text(l10n.tokenNoAccount)),
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}
