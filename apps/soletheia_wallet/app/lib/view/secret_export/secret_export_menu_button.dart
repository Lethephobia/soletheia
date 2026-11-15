import 'package:application/application.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class SecretExportMenuButton<T> extends StatefulWidget {
  const SecretExportMenuButton({
    super.key,
    required this.label,
    required this.dialogBuilder,
    required this.export,
    this.additionalItems = const [],
  });

  final String label;
  final Widget Function(BuildContext, T) dialogBuilder;
  final Future<T> Function()? export;
  final List<Widget> additionalItems;

  @override
  State<SecretExportMenuButton<T>> createState() =>
      _SecretExportMenuButtonState<T>();
}

class _SecretExportMenuButtonState<T> extends State<SecretExportMenuButton<T>> {
  bool _exporting = false;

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
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.key_outlined),
          onPressed: widget.export == null || _exporting ? null : _export,
          child: Text(widget.label),
        ),
        ...widget.additionalItems,
      ],
      builder: (context, controller, _) {
        return IconButton(
          tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
          icon: const Icon(Icons.more_vert),
          onPressed: _exporting
              ? null
              : () {
                  if (controller.isOpen) {
                    controller.close();
                  } else {
                    controller.open();
                  }
                },
        );
      },
    );
  }
}
