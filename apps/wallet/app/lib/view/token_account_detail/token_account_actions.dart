import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../button_group.dart';
import '../../l10n.dart';
import '../../routing/root.dart';
import '../../routing/token_list.dart';

class TokenAccountActions extends StatelessWidget {
  const TokenAccountActions({
    super.key,
    required this.account,
    required this.isOwned,
    required this.isCloseAuthority,
    required this.canBurn,
    required this.canClose,
    required this.symbol,
  });

  final TokenAccount account;
  final bool isOwned;
  final bool isCloseAuthority;
  final bool canBurn;
  final bool canClose;
  final TokenSymbol? symbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = account.address.value.toBase58();
    final mint = account.mint.value.toBase58();
    final asset = symbol?.value.trim() ?? '';

    void send() {
      TokenSendRoute(mint: mint, source: address).push<void>(context);
    }

    void swap() {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.tokenSwapPreview(asset.isEmpty ? mint : asset)),
          ),
        );
    }

    return StandardButtonGroup(
      actions: [
        if (isOwned) ...[
          (
            onPressed: () =>
                ReceiveRoute(tokenAccount: address).goRelative(context),
            icon: Icons.south_west,
            label: l10n.receiveTitle,
          ),
          (
            onPressed: account.frozen ? null : send,
            icon: Icons.north_east,
            label: l10n.tokenSend,
          ),
          (
            onPressed: account.frozen ? null : swap,
            icon: Icons.swap_horiz,
            label: l10n.tokenSwap,
          ),
        ],
        if (isOwned && canBurn)
          (
            onPressed: () => TokenBurnRoute(
              mint: mint,
              account: address,
            ).push<void>(context),
            icon: Icons.local_fire_department_outlined,
            label: l10n.tokenBurn,
          ),
        if (isCloseAuthority)
          (
            onPressed: canClose
                ? () {
                    TokenAccountCloseRoute(account: address)
                        .push<void>(context);
                  }
                : null,
            icon: Icons.close,
            label: l10n.tokenAccountDetailClose,
          ),
        AccountActions.transactions(context),
      ],
    );
  }
}
