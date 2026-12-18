import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import 'secret_export_action.dart';

class SecretExportMenuButton<T> extends StatefulWidget {
  const SecretExportMenuButton({
    super.key,
    required this.label,
    required this.dialogBuilder,
    required this.export,
    this.additionalItems = const [],
    required this.contextMenuRegionBuilder,
  });

  final Widget Function(Widget menuButton, {required bool suppressHover})
  contextMenuRegionBuilder;
  final String label;
  final Widget Function(BuildContext, T) dialogBuilder;
  final Future<T> Function()? export;
  final List<({IconData icon, String label, VoidCallback? onPressed})>
  additionalItems;

  @override
  State<SecretExportMenuButton<T>> createState() =>
      _SecretExportMenuButtonState<T>();
}

class _SecretExportMenuButtonState<T> extends State<SecretExportMenuButton<T>> {
  static const _sheetMinimumPadding = EdgeInsets.only(bottom: 16);

  final _buttonKey = GlobalKey();
  bool _suppressRowHover = false;

  @override
  Widget build(BuildContext context) {
    return SecretExportAction<T>(
      dialogBuilder: widget.dialogBuilder,
      export: widget.export,
      builder: _buildMenu,
    );
  }

  Widget _buildMenu(VoidCallback? onExport) {
    final exporting = widget.export != null && onExport == null;
    final actions = <({IconData icon, String label, VoidCallback? onPressed})>[
      (
        icon: Icons.key_outlined,
        label: widget.label,
        onPressed: onExport,
      ),
      ...widget.additionalItems,
    ];
    final tooltip = MaterialLocalizations.of(context).moreButtonTooltip;
    Future<void> openSheet() async {
      final selected = await showModalBottomSheet<VoidCallback>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        builder: (sheetContext) {
          return SafeArea(
            top: false,
            minimum: _sheetMinimumPadding,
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
                        : () => Navigator.pop(sheetContext, action.onPressed),
                  ),
              ],
            ),
          );
        },
      );
      if (mounted) selected?.call();
    }

    Widget buildSheetButton() {
      return IconButton(
        tooltip: tooltip,
        icon: const Icon(Icons.more_vert),
        onPressed: exporting ? null : openSheet,
      );
    }

    final compact = Bp.of(context) == Bp.compact;
    final regionBuilder = widget.contextMenuRegionBuilder;
    return MenuAnchor(
      consumeOutsideTap: true,
      menuChildren: [
        for (final action in actions)
          MenuItemButton(
            leadingIcon: Icon(action.icon),
            onPressed: action.onPressed,
            child: Text(action.label),
          ),
      ],
      builder: (context, controller, _) {
        final button = compact
            ? buildSheetButton()
            : IconButton(
                key: _buttonKey,
                tooltip: tooltip,
                icon: const Icon(Icons.more_vert),
                onPressed: exporting
                    ? null
                    : () {
                        if (controller.isOpen) {
                          controller.close();
                          return;
                        }
                        final anchor = context.findRenderObject()! as RenderBox;
                        final button =
                            _buttonKey.currentContext!.findRenderObject()!
                                as RenderBox;
                        controller.open(
                          position: button.localToGlobal(
                            Offset(0, button.size.height),
                            ancestor: anchor,
                          ),
                        );
                      },
              );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapUp: exporting
              ? null
              : (details) {
                  setState(() => _suppressRowHover = true);
                  controller.open(position: details.localPosition);
                },
          child: MouseRegion(
            onHover: (_) {
              if (_suppressRowHover && !controller.isOpen) {
                setState(() => _suppressRowHover = false);
              }
            },
            child: GestureDetector(
              supportedDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
              onLongPressStart: exporting
                  ? null
                  : (details) {
                      if (compact) {
                        openSheet();
                      } else {
                        controller.open(position: details.localPosition);
                      }
                    },
              child: regionBuilder(button, suppressHover: _suppressRowHover),
            ),
          ),
        );
      },
    );
  }
}
