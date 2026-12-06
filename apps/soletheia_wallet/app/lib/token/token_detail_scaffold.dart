import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import '../wallet_account/wallet_account_menu_button.dart';

class TokenDetailScaffold extends StatelessWidget {
  const TokenDetailScaffold({
    super.key,
    required this.address,
    required this.title,
    this.flexibleTitle,
    required this.body,
    this.leading,
    this.progress,
    this.expandedHeight,
  });

  final double? expandedHeight;
  final String address;
  final String title;
  final Widget? flexibleTitle;
  final Widget? leading;
  final Widget? progress;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final actions = wide ? null : const [WalletAccountMenuButton()];
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: flexibleTitle == null
          ? AppBar(
              centerTitle: false,
              leading: leading,
              backgroundColor: surface,
              scrolledUnderElevation: 0,
              title: Text(title),
              actions: actions,
            )
          : null,
      body: SafeArea(
        child: DetailSelectionArea(
          child: CustomScrollView(
            primary: false,
            key: PageStorageKey(address),
            slivers: [
              if (flexibleTitle != null)
                Theme(
                  // SliverAppBar.medium uses headlineSmall for its expanded title.
                  // Medium flexible uses headlineMedium.
                  data: theme.copyWith(
                    textTheme: theme.textTheme.copyWith(
                      headlineSmall: theme.textTheme.headlineMedium,
                    ),
                  ),
                  child: SliverAppBar.medium(
                    expandedHeight: expandedHeight,
                    primary: false,
                    centerTitle: false,
                    leading: leading,
                    backgroundColor: surface,
                    scrolledUnderElevation: 0,
                    title: flexibleTitle,
                    actions: actions,
                  ),
                ),
              if (progress case final progress?)
                PinnedHeaderSliver(child: progress),
              body,
            ],
          ),
        ),
      ),
    );
    if (!wide) return scaffold;
    return Card.filled(
      color: surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
