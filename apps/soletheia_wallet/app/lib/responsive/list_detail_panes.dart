import 'package:material_ui/material_ui.dart';

import 'detail_pane.dart';
import 'list_pane.dart';

class ListDetailPanes extends StatelessWidget {
  const ListDetailPanes({
    super.key,
    required this.list,
    required this.navigator,
  });

  // The list owns these insets so a scrollable can apply them to its content.
  static const listPadding = EdgeInsets.fromLTRB(16, 0, 16, 16);
  static const _detailPadding = EdgeInsetsDirectional.only(end: 16, bottom: 16);
  final Widget list;
  final Widget navigator;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Row(
          children: [
            ListPane(horizontalInset: listPadding.horizontal, child: list),
            Expanded(
              child: Padding(
                padding: _detailPadding,
                child: DetailPane.measure(child: navigator),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
