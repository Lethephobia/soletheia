import 'package:material_ui/material_ui.dart';

import 'bp.dart';
import 'detail_pane.dart';
import 'list_pane.dart';
import 'pane_breakpoint.dart';

class ListDetailLayout extends StatelessWidget {
  const ListDetailLayout({
    super.key,
    required this.title,
    required this.actions,
    required this.list,
    required this.navigator,
  });

  static const _padding = 16.0;
  final String title;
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
        title: Text(title),
        actions: actions,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, _padding),
          child: Row(
            spacing: _padding,
            children: [
              ListPane(child: list),
              Expanded(child: DetailPane.measure(child: navigator)),
            ],
          ),
        ),
      ),
    );
  }
}
