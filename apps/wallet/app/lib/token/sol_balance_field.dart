import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'sol_amount_label.dart';
import 'token_detail_field.dart';

class SolBalanceField extends StatelessWidget {
  const SolBalanceField({super.key, required this.lamports});

  final Lamports lamports;

  @override
  Widget build(BuildContext context) {
    return TokenDetailField(
      label: AppLocalizations.of(context).accountDetailBalance,
      value: SolAmountLabel(selectable: true, lamports: lamports),
    );
  }
}
