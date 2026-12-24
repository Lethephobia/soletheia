import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../../responsive.dart';
import '../token_list.dart';

class AccountTokensShell extends InheritedWidget {
  AccountTokensShell({
    super.key,
    required this.address,
    required String? selectedMint,
    required String? selectedAssetId,
    required Widget navigator,
  }) : super(
         child: DefaultTabController(
           key: ValueKey(address),
           length: 2,
           initialIndex: selectedAssetId == null ? 0 : 1,
           child: PaneBreakpoint.measure(
             child: TokenListLayout(
               selectedMint: selectedMint,
               selectedAssetId: selectedAssetId,
               navigator: navigator,
             ),
           ),
         ),
       );

  final AccountAddress address;

  static AccountAddress? addressOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AccountTokensShell>()
        ?.address;
  }

  @override
  bool updateShouldNotify(AccountTokensShell oldWidget) {
    return address != oldWidget.address;
  }
}
