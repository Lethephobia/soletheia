import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class ProgramIdlTabLabel extends StatelessWidget {
  const ProgramIdlTabLabel({
    super.key,
    required this.label,
    required this.matchCount,
  });

  static const _spacing = 4.0;

  final String label;
  final int? matchCount;

  @override
  Widget build(BuildContext context) {
    final count = matchCount;
    if (count == null) return Text(label);
    return Semantics(
      label: AppLocalizations.of(context).programIdlSearchTab(label, count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _spacing,
        children: [
          Text(label),
          if (count > 0) Badge.count(count: count),
        ],
      ),
    );
  }
}
