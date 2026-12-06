import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../view/receive.dart';

class WalletAccountShell extends StatefulWidget {
  const WalletAccountShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<WalletAccountShell> createState() => _WalletAccountShellState();
}

class _WalletAccountShellState extends State<WalletAccountShell> {
  static const _collapsedRailWidth = 80.0;
  static const _extendedFabPadding = EdgeInsetsDirectional.only(
    start: 12,
    top: 8,
  );

  bool _isExtended = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showsNavigationRail = Bp.of(context).isAtLeast(Bp.medium);
    final navigationShell = widget.navigationShell;
    final isTokenBranch = navigationShell.currentIndex == 0;
    final parameters = GoRouterState.of(context).pathParameters;
    final showsBottomNavigation =
        !showsNavigationRail &&
        !parameters.containsKey('mint') &&
        !parameters.containsKey('signature') &&
        !parameters.containsKey('assetId');
    return Scaffold(
      floatingActionButton: showsBottomNavigation && isTokenBranch
          ? const ReceiveFab(extended: false)
          : null,
      bottomNavigationBar: !showsBottomNavigation
          ? null
          : NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: navigationShell.goBranch,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.token_outlined),
                  selectedIcon: const Icon(Icons.token),
                  label: l10n.navigationTokenLabel,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.history),
                  label: l10n.navigationHistoryLabel,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.swap_vert),
                  label: l10n.navigationTradeLabel,
                ),
              ],
            ),
      body: Row(
        children: [
          if (showsNavigationRail)
            SafeArea(
              child: IntrinsicWidth(
                child: NavigationRail(
                  minWidth: _collapsedRailWidth,
                  extended: _isExtended,
                  labelType: _isExtended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: navigationShell.goBranch,
                  leading: Align(
                    alignment: _isExtended
                        ? AlignmentDirectional.centerStart
                        : Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: _isExtended
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: _collapsedRailWidth,
                          child: Center(
                            child: IconButton(
                              tooltip: _isExtended
                                  ? l10n.navigationCollapseLabel
                                  : l10n.navigationExpandLabel,
                              onPressed: () {
                                setState(() => _isExtended = !_isExtended);
                              },
                              icon: Icon(
                                _isExtended ? Icons.menu_open : Icons.menu,
                              ),
                            ),
                          ),
                        ),
                        if (isTokenBranch)
                          Padding(
                            padding: _isExtended
                                ? _extendedFabPadding
                                : const EdgeInsets.only(top: 8),
                            child: ReceiveFab(extended: _isExtended),
                          ),
                      ],
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.token_outlined),
                      selectedIcon: const Icon(Icons.token),
                      label: Text(l10n.navigationTokenLabel, softWrap: false),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.history),
                      label: Text(l10n.navigationHistoryLabel, softWrap: false),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.swap_vert),
                      label: Text(l10n.navigationTradeLabel, softWrap: false),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            key: const ValueKey('account-content'),
            child: navigationShell,
          ),
        ],
      ),
    );
  }
}
