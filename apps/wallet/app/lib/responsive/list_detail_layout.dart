import 'package:material_ui/material_ui.dart';

import 'bp.dart';
import 'list_detail_panes.dart';
import 'pane_breakpoint.dart';

class ListDetailLayout extends StatelessWidget {
  const ListDetailLayout({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    required this.list,
    required this.navigator,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final Widget list;
  final Widget navigator;

  @override
  Widget build(BuildContext context) {
    if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) return navigator;
    return Scaffold(
      appBar: AppBar(
        notificationPredicate: (_) => false,
        automaticallyImplyLeading: false,
        leading: leading,
        title: Text(title),
        actions: actions,
      ),
      body: ListDetailPanes(list: list, navigator: navigator),
    );
  }
}
