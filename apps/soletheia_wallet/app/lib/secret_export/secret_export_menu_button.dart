import 'package:application/application.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../responsive.dart';

class SecretExportMenuButton<T> extends StatefulWidget {
  const SecretExportMenuButton({
    super.key,
    required this.label,
    required this.dialogBuilder,
    required this.export,
    this.additionalItems = const [],
    this.contextMenuRegionBuilder,
  });

  final Widget Function(Widget menuButton, {required bool suppressHover})?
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
  bool _exporting = false;
  bool _suppressRowHover = false;

  Future<void> _export() async {
    final export = widget.export;
    if (_exporting || export == null) return;
    final router = GoRouter.of(context);
    final location = router.state.uri;
    bool canShowResult() {
      return widget.export != null &&
          ModalRoute.of(context)?.isCurrent == true &&
          router.state.uri == location;
    }

    setState(() => _exporting = true);
    try {
      final value = await export();
      if (!mounted || !canShowResult()) return;
      await showDialog<void>(
        context: context,
        useRootNavigator: true,
        builder: (context) => widget.dialogBuilder(context, value),
      );
    } on MnemonicExporterException catch (error) {
      if (!mounted || !canShowResult()) return;
      final l10n = AppLocalizations.of(context);
      final message = switch (error) {
        MnemonicExporterNotFoundException() => l10n.secretExportNotFound,
        MnemonicExporterInvalidRecordException() =>
          l10n.secretExportInvalidRecord,
        MnemonicExporterStorageException(:final status) =>
          l10n.secretExportKeychainFailure(status),
        MnemonicExporterUnsupportedException() => l10n.secretExportUnsupported,
        MnemonicExporterCanceledException() => null,
      };
      _showError(message);
    } on PrivateKeyExporterException catch (error) {
      if (!mounted || !canShowResult()) return;
      final l10n = AppLocalizations.of(context);
      final message = switch (error) {
        PrivateKeyExporterNotFoundException() => l10n.secretExportNotFound,
        PrivateKeyExporterInvalidRecordException() =>
          l10n.secretExportInvalidRecord,
        PrivateKeyExporterStorageException(:final status) =>
          l10n.secretExportKeychainFailure(status),
        PrivateKeyExporterUnsupportedException() =>
          l10n.secretExportUnsupported,
        PrivateKeyExporterCanceledException() => null,
      };
      _showError(message);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _showError(String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final actions = <({IconData icon, String label, VoidCallback? onPressed})>[
      (
        icon: Icons.key_outlined,
        label: widget.label,
        onPressed: widget.export == null || _exporting ? null : _export,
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
        onPressed: _exporting ? null : openSheet,
      );
    }

    final compact = Bp.of(context) == Bp.compact;
    final regionBuilder = widget.contextMenuRegionBuilder;
    if (compact && regionBuilder == null) return buildSheetButton();
    return MenuAnchor(
      consumeOutsideTap: regionBuilder != null,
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
                onPressed: _exporting
                    ? null
                    : () {
                        if (controller.isOpen) {
                          controller.close();
                          return;
                        }
                        if (regionBuilder == null) {
                          controller.open();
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
        if (regionBuilder == null) return button;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapUp: _exporting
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
              onLongPressStart: _exporting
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
