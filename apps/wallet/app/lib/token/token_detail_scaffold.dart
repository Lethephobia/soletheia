import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import '../wallet_account/wallet_account_menu_button.dart';

class TokenDetailScaffold extends StatelessWidget {
  const TokenDetailScaffold({
    super.key,
    required this.address,
    required this.title,
    this.subtitle,
    this.flexibleTitle,
    required this.body,
    this.leading,
    this.actions = const [WalletAccountMenuButton()],
    this.progress,
    this.expandedHeight,
    this.isBodySelectable = false,
  });

  final double? expandedHeight;
  final bool isBodySelectable;
  final String address;
  final String title;
  final String? subtitle;
  final Widget? flexibleTitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? progress;
  final Widget body;

  static const _subtitleToolbarHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final actions = wide ? null : this.actions;
    final scrollView = CustomScrollView(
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
        if (progress case final progress?) PinnedHeaderSliver(child: progress),
        body,
      ],
    );
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: flexibleTitle == null
          ? AppBar(
              centerTitle: false,
              toolbarHeight: subtitle == null ? null : _subtitleToolbarHeight,
              leading: leading,
              backgroundColor: surface,
              scrolledUnderElevation: 0,
              title: switch (subtitle) {
                null => Text(title),
                final subtitle => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              },
              actions: actions,
            )
          : null,
      body: SafeArea(
        child: isBodySelectable
            ? DetailSelectionArea(child: scrollView)
            : scrollView,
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
