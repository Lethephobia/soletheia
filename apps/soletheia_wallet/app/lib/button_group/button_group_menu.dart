import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import 'button_group_action.dart';

class ButtonGroupMenu extends StatefulWidget {
  ButtonGroupMenu({
    super.key,
    required List<ButtonGroupAction> actions,
    required this.builder,
  }) : groups = [(heading: null, actions: actions)];

  const ButtonGroupMenu.grouped({
    super.key,
    required this.groups,
    required this.builder,
  });

  final List<({String? heading, List<ButtonGroupAction> actions})> groups;
  final Widget Function(VoidCallback toggle, bool isOpen) builder;

  @override
  State<ButtonGroupMenu> createState() => _ButtonGroupMenuState();
}

class _ButtonGroupMenuState extends State<ButtonGroupMenu> {
  static const _menuHorizontalPadding = 12.0;

  bool _sheetOpen = false;

  Future<void> _openSheet() async {
    if (_sheetOpen) return;
    final groups = widget.groups;
    setState(() => _sheetOpen = true);
    final action = await showModalBottomSheet<ButtonGroupAction>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final group in groups) ...[
                if (group.heading case final heading?)
                  _heading(context, heading, horizontalPadding: 16),
                for (final action in group.actions)
                  ListTile(
                    leading: Icon(action.icon),
                    title: Text(action.label),
                    enabled: action.onPressed != null,
                    onTap: action.onPressed == null
                        ? null
                        : () => Navigator.pop(context, action),
                  ),
              ],
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    setState(() => _sheetOpen = false);
    action?.onPressed?.call();
  }

  Widget _heading(
    BuildContext context,
    String label, {
    required double horizontalPadding,
  }) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          4,
        ),
        child: Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (Bp.of(context) == Bp.compact) {
      return widget.builder(_openSheet, _sheetOpen);
    }
    return MenuAnchor(
      menuChildren: [
        for (final group in widget.groups) ...[
          if (group.heading case final heading?)
            _heading(
              context,
              heading,
              horizontalPadding: _menuHorizontalPadding,
            ),
          for (final action in group.actions)
            MenuItemButton(
              style: group.heading == null
                  ? null
                  : const ButtonStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(
                          horizontal: _menuHorizontalPadding,
                        ),
                      ),
                    ),
              leadingIcon: Icon(action.icon),
              onPressed: action.onPressed,
              child: Text(action.label),
            ),
        ],
      ],
      builder: (_, controller, _) {
        return widget.builder(
          controller.isOpen ? controller.close : controller.open,
          controller.isOpen,
        );
      },
    );
  }
}
