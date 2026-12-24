import 'package:application/application.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class SecretExportAction<T> extends StatefulWidget {
  const SecretExportAction({
    super.key,
    required this.export,
    required this.dialogBuilder,
    required this.builder,
  });

  final Future<T> Function()? export;
  final Widget Function(BuildContext, T) dialogBuilder;
  final Widget Function(VoidCallback? onExport) builder;

  @override
  State<SecretExportAction<T>> createState() => _SecretExportActionState<T>();
}

class _SecretExportActionState<T> extends State<SecretExportAction<T>> {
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
    return widget.builder(widget.export == null || _exporting ? null : _export);
  }
}
