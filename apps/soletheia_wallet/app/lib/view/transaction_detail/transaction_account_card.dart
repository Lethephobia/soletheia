import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../transaction/transaction_account_tile.dart';
import 'transaction_balance_change_body.dart';

class TransactionAccountCard extends StatelessWidget {
  const TransactionAccountCard({
    super.key,
    required this.account,
    required this.index,
    required this.solChange,
    required this.tokenChanges,
    required this.symbols,
  });

  final TransactionAccount account;
  final TransactionAccountIndex index;
  final ({Lamports before, Lamports after})? solChange;
  final List<TransactionTokenBalanceChange> tokenChanges;
  final Map<MintAccountAddress, TokenSymbol> symbols;

  @override
  Widget build(BuildContext context) {
    return TransactionAccountTile(
      account: account,
      index: index,
      body: solChange == null && tokenChanges.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  if (solChange case (:final before, :final after))
                    TransactionBalanceChangeBody.sol(
                      before: before,
                      after: after,
                    ),
                  for (final change in tokenChanges)
                    TransactionBalanceChangeBody.token(
                      change: change,
                      symbol: symbols[change.mint],
                    ),
                ],
              ),
            ),
    );
  }
}
