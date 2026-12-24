import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';

class ProgramIdlSearchHistoryMenu extends StatelessWidget {
  const ProgramIdlSearchHistoryMenu({
    super.key,
    required this.onRemove,
    required this.child,
  });

  final VoidCallback onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).programIdlRemoveSearch;
    return MenuAnchor(
      useRootOverlay: true,
      consumeOutsideTap: true,
      menuChildren: [
        MenuItemButton(
          autofocus: true,
          leadingIcon: const Icon(Icons.delete_outline),
          onPressed: onRemove,
          child: Text(label),
        ),
      ],
      builder: (context, controller, child) {
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.contextMenu):
                controller.open,
            const SingleActivator(LogicalKeyboardKey.f10, shift: true):
                controller.open,
          },
          child: GestureDetector(
            excludeFromSemantics: true,
            onSecondaryTapUp: (details) {
              controller.open(position: details.localPosition);
            },
            child: GestureDetector(
              excludeFromSemantics: true,
              supportedDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
              onLongPressStart: (details) {
                if (Bp.of(context) == Bp.compact) {
                  _openSheet(context);
                } else {
                  controller.open(position: details.localPosition);
                }
              },
              child: child,
            ),
          ),
        );
      },
      child: Semantics(
        customSemanticsActions: {CustomSemanticsAction(label: label): onRemove},
        child: child,
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final remove = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(AppLocalizations.of(context).programIdlRemoveSearch),
            onTap: () => Navigator.pop(context, true),
          ),
        );
      },
    );
    if (context.mounted && remove == true) onRemove();
  }
}
