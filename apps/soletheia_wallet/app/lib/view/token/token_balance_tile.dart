import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TokenBalanceTile extends StatelessWidget {
  const TokenBalanceTile.sol(Sol sol, {super.key}) : _sol = sol, _token = null;

  const TokenBalanceTile.mint(TokenHolding token, {super.key})
    : _sol = null,
      _token = token;

  final Sol? _sol;
  final TokenHolding? _token;
  static const _solDecimals = 9;

  @override
  Widget build(BuildContext context) {
    if (_sol case final sol?) {
      return ListTile(
        title: Text(AppLocalizations.of(context).tokenSolBalance),
        subtitle: Text(_formatAmount(sol.lamports.value, _solDecimals)),
      );
    }
    final token = _token!;
    final address = base58.encode(token.mintAccount.address.value.bytes);
    return ListTile(
      title: Tooltip(
        message: address,
        child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      subtitle: Text(
        _formatAmount(
          token.totalAmount.value,
          token.mintAccount.decimals.value,
        ),
      ),
    );
  }

  static String _formatAmount(BigInt amount, int decimals) {
    final digits = amount.toString().padLeft(decimals + 1, '0');
    final point = digits.length - decimals;
    final fraction = digits.substring(point).replaceFirst(RegExp(r'0+$'), '');
    final whole = digits.substring(0, point);
    return fraction.isEmpty ? whole : '$whole.$fraction';
  }
}
