import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../../responsive.dart';
import '../../view/transaction_history.dart';
import 'account_transactions_app_bar.dart';

/// The fixed address belongs to the whole stack, including logs and CPI calls.
class AccountTransactionsShell extends InheritedWidget {
  AccountTransactionsShell({
    super.key,
    required this.address,
    required String? selectedSignature,
    required Widget navigator,
  }) : super(
         child: PaneBreakpoint.measure(
           child: Builder(
             builder: (context) {
               if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
                 return navigator;
               }
               return Scaffold(
                 appBar: const AccountTransactionsAppBar(),
                 body: ListDetailPanes(
                   list: TransactionHistoryView(
                     selectedSignature: selectedSignature,
                   ),
                   navigator: navigator,
                 ),
               );
             },
           ),
         ),
       );

  final AccountAddress address;

  static AccountAddress? addressOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AccountTransactionsShell>()
        ?.address;
  }

  @override
  bool updateShouldNotify(AccountTransactionsShell oldWidget) {
    return address != oldWidget.address;
  }
}
