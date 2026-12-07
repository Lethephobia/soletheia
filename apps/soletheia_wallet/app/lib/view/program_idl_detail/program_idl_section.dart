import 'package:material_ui/material_ui.dart';

/// Expands into a sliver so even large IDLs only lay out the visible rows.
class ProgramIdlSection extends StatefulWidget {
  const ProgramIdlSection({
    super.key,
    required this.title,
    required this.action,
    required this.sliver,
  });

  final String title;
  final Widget action;
  final Widget sliver;

  @override
  State<ProgramIdlSection> createState() => _ProgramIdlSectionState();
}

class _ProgramIdlSectionState extends State<ProgramIdlSection> {
  static const _padding = EdgeInsets.only(top: 8);
  static const _radius = BorderRadius.all(Radius.circular(12));
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SelectionContainer.disabled(
            child: Padding(
              padding: _padding,
              child: Material(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: _radius,
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  expanded: _expanded,
                  child: ListTile(
                    leading: Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                    ),
                    title: Text(widget.title),
                    trailing: widget.action,
                    onTap: () => setState(() => _expanded = !_expanded),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_expanded) widget.sliver,
      ],
    );
  }
}
