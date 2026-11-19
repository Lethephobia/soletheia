import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../view/receive.dart';
import 'account_layout.dart';

class AccountShell extends StatelessWidget {
  const AccountShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return AccountLayout(
      primaryActionBuilder: navigationShell.currentIndex == 0
          ? (extended) => ReceiveFab(extended: extended)
          : null,
      selectedIndex: navigationShell.currentIndex,
      showBottomNavigation: !GoRouterState.of(context).pathParameters
          .containsKey('mint'),
      onDestinationSelected: (index) => navigationShell.goBranch(index),
      child: navigationShell,
    );
  }
}
