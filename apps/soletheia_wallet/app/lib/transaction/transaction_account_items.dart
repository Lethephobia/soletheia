import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../account/account.dart';
import '../token/mint_display_info.dart';
import 'transaction_account_item.dart';
import 'transfer_checked_mint_view_model.dart';

List<TransactionAccountItem> transactionAccountItems(
  Ref ref,
  List<TransactionAccount> accounts,
  TransactionBalances? balances,
) {
  final preview = balances is TransactionSimulation;
  final changes = balances?.tokenBalanceChanges;
  final before = {
    for (final balance
        in balances?.preTokenBalances ?? const <TransactionTokenBalance>[])
      balance.accountIndex: balance.mint,
  };
  final after = {
    for (final balance
        in balances?.postTokenBalances ?? const <TransactionTokenBalance>[])
      balance.accountIndex: balance.mint,
  };
  final infos = <MintAccountAddress, TokenDisplayInfo>{};
  final rows = <TransactionAccountItem>[];
  for (final (i, account) in accounts.indexed) {
    final index = TransactionAccountIndex(i);
    // Subscribe once per address, including offscreen rows.
    if (preview || !(balances?.isAccountClosedAt(index) ?? false)) {
      ref.watch(
        accountProvider(account.pubkey.toBase58()).select((_) => null),
      );
    }
    final oldMint = before[index];
    final newMint = after[index];
    final replaced =
        balances?.err == null &&
        oldMint != null &&
        newMint != null &&
        oldMint != newMint;
    final deltas = changes?[index];

    TransactionAccountItem row(
      MintAccountAddress? mint, {
      bool previous = false,
    }) {
      // WSOL is backed by these same lamports. SyncNative alone moves no SOL.
      final token = mint == null || mint.isNative
          ? null
          : deltas?.where((change) => change.mint == mint).firstOrNull;
      final info = token == null
          ? const TokenDisplayInfo()
          : infos.putIfAbsent(token.mint, () {
              final held = preview
                  ? ref.watch(
                      transferCheckedMintViewModelProvider(token.mint)
                          .select((mint) => mint?.info),
                    )
                  : null;
              if (held != null && held.symbol != null) return held;
              final resolved = ref.watch(mintDisplayInfoProvider(token.mint));
              if (held?.image case final image?) {
                return resolved.copyWith(image: image);
              }
              return resolved;
            });
      return TransactionAccountItem(
        index: index,
        isPrevious: previous,
        tokenChange: token,
        tokenInfo: info,
        solChange: previous ? null : balances?.solBalanceChangeAt(index),
      );
    }

    if (replaced) rows.add(row(oldMint, previous: true));
    rows.add(row(newMint ?? oldMint));
  }
  return rows;
}
