import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import 'button_group_action.dart';

class ButtonGroupOverflow extends StatelessWidget {
  const ButtonGroupOverflow({
    super.key,
    required this.actions,
    required this.statesController,
    required this.style,
  });

  final List<ButtonGroupAction> actions;
  final WidgetStatesController statesController;
  final ButtonStyle style;

  Future<void> _openSheet(BuildContext context) async {
    final action = await showModalBottomSheet<ButtonGroupAction>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          top: false,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final action in actions)
                ListTile(
                  leading: Icon(action.icon),
                  title: Text(action.label),
                  onTap: () => Navigator.pop(context, action),
                ),
            ],
          ),
        );
      },
    );
    if (context.mounted) action?.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    Widget moreButton(VoidCallback open) {
      return Tooltip(
        message: MaterialLocalizations.of(context).moreButtonTooltip,
        child: FilledButton.tonal(
          statesController: statesController,
          style: style,
          onPressed: open,
          child: const Icon(Icons.more_horiz),
        ),
      );
    }

    if (Bp.of(context) == Bp.compact) {
      return moreButton(() => _openSheet(context));
    }
    return MenuAnchor(
      menuChildren: [
        for (final action in actions)
          MenuItemButton(
            leadingIcon: Icon(action.icon),
            onPressed: action.onPressed,
            child: Text(action.label),
          ),
      ],
      builder: (_, controller, _) {
        return moreButton(
          controller.isOpen ? controller.close : controller.open,
        );
      },
    );
  }
}
