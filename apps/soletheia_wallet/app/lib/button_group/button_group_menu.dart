import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import 'button_group_action.dart';

class ButtonGroupMenu extends StatefulWidget {
  const ButtonGroupMenu({
    super.key,
    required this.actions,
    required this.builder,
  });

  final List<ButtonGroupAction> actions;
  final Widget Function(VoidCallback toggle, bool isOpen) builder;

  @override
  State<ButtonGroupMenu> createState() => _ButtonGroupMenuState();
}

class _ButtonGroupMenuState extends State<ButtonGroupMenu> {
  bool _sheetOpen = false;

  Future<void> _openSheet() async {
    if (_sheetOpen) return;
    final actions = widget.actions;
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
              for (final action in actions)
                ListTile(
                  leading: Icon(action.icon),
                  title: Text(action.label),
                  enabled: action.onPressed != null,
                  onTap: action.onPressed == null
                      ? null
                      : () => Navigator.pop(context, action),
                ),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    setState(() => _sheetOpen = false);
    action?.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (Bp.of(context) == Bp.compact) {
      return widget.builder(_openSheet, _sheetOpen);
    }
    return MenuAnchor(
      menuChildren: [
        for (final action in widget.actions)
          MenuItemButton(
            leadingIcon: Icon(action.icon),
            onPressed: action.onPressed,
            child: Text(action.label),
          ),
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
