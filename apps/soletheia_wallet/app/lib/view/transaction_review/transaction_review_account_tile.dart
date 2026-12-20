import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_address_avatar.dart';
import '../../account/account_list_tile.dart';
import '../../l10n.dart';
import '../../token/token_account_avatar.dart';
import '../../token/token_detail_tile.dart';
import '../../transaction/transaction_balance_changes.dart';
import '../../transaction/transaction_history_labels.dart';
import '../../transaction/transaction_index_label.dart';
import '../../transaction/transfer_checked_mint_view_model.dart';
import 'transaction_review_account.dart';

class TransactionReviewAccountTile extends ConsumerWidget {
  const TransactionReviewAccountTile({
    super.key,
    required this.row,
    required this.isFirst,
    required this.isLast,
  });

  final TransactionReviewAccount row;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = row.item;
    final index = item.index;
    final account = row.account;
    final suffix = TransactionIndexLabel(
      index.value.toString(),
      suffix: TransactionHistoryLabels.accountRoles(l10n, account, index),
    );
    final trailing = item.tokenChange == null && item.solChange == null
        ? null
        : TransactionBalanceChanges(item: item);
    final token = row.createdToken;
    final Widget tile;
    if (token != null || row.createdSystem) {
      tile = TokenDetailTile(
        isFirst: isFirst,
        isLast: isLast,
        leading: switch (token) {
          TransactionTokenBalance(:final owner?, :final mint) =>
            TokenAccountAvatar(
              owner: owner,
              info:
                  ref.watch(transferCheckedMintViewModelProvider(mint))?.info ??
                  const TokenDisplayInfo(),
            ),
          _ => AccountAddressAvatar(address: account.pubkey, radius: 18),
        },
        title: Text(
          token == null ? l10n.accountKindSystem : l10n.accountKindToken,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        titleSuffix: suffix,
        wrapTitleSuffix: true,
        subtitle: Text(
          account.pubkey.toBase58(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: trailing,
        onTap: null,
      );
    } else {
      tile = AccountListTile(
        address: account.pubkey,
        isClosed: item.isPrevious,
        canOpen: false,
        isFirst: isFirst,
        isLast: isLast,
        titleSuffix: suffix,
        wrapTitleSuffix: true,
        trailing: trailing,
      );
    }
    return CardTheme(
      data: CardTheme.of(context).copyWith(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        elevation: 0,
      ),
      child: tile,
    );
  }
}
