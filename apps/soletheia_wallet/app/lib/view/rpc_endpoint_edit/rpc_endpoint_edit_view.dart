import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import 'rpc_endpoint_edit_status.dart';
import 'rpc_endpoint_edit_view_model.dart';

class RpcEndpointEditView extends ConsumerWidget {
  const RpcEndpointEditView({super.key, required this.cluster});

  final Cluster cluster;

  static const _padding = 24.0;
  static const _maxWidth = 480.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = rpcEndpointEditViewModelProvider(cluster);
    final state = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final busy = state.isSaving;
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    ref.listen(provider.select((state) => state.status), (_, next) {
      if (next == RpcEndpointEditStatus.saved) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.rpcEndpointSaved)));
        Navigator.of(context).pop();
      }
    });
    final save = TextButton(
      onPressed: state.canSave ? model.save : null,
      child: Text(l10n.rpcEndpointSaveLabel),
    );
    final cancel = busy ? null : () => Navigator.of(context).maybePop();
    final field = switch (state.current) {
      AsyncData() => TextFormField(
        initialValue: state.text,
        enabled: !busy,
        keyboardType: TextInputType.url,
        autocorrect: false,
        enableSuggestions: false,
        onChanged: model.edit,
        decoration: InputDecoration(
          labelText: l10n.rpcEndpointLabel,
          helperText: clusterLabel(l10n, cluster),
          errorMaxLines: 3,
          errorText: switch (state.status) {
            RpcEndpointEditStatus.invalid => l10n.rpcEndpointInvalid,
            RpcEndpointEditStatus.mismatch => l10n.rpcEndpointMismatch,
            RpcEndpointEditStatus.unavailable => l10n.rpcEndpointUnavailable,
            RpcEndpointEditStatus.failed => l10n.rpcEndpointSaveFailure,
            _ => null,
          },
        ),
      ),
      AsyncError() || AsyncLoading() =>
        busy
            ? const SizedBox.shrink()
            : Center(
                child: CircularProgressIndicator(
                  semanticsLabel: l10n.rpcEndpointEditLoading,
                ),
              ),
    };
    final title = Text(l10n.rpcEndpointEditTitle);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (busy)
          LinearProgressIndicator(semanticsLabel: l10n.rpcEndpointSaving),
        field,
      ],
    );
    return DiscardChangesScope(
      hasChanges: state.hasChanges,
      locked: busy,
      child: Bp.of(context).isAtLeast(Bp.medium)
          ? AlertDialog(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              title: title,
              content: SizedBox(width: _maxWidth, child: content),
              scrollable: true,
              actions: [
                TextButton(
                  onPressed: cancel,
                  child: Text(material.cancelButtonLabel),
                ),
                save,
              ],
            )
          : Dialog.fullscreen(
              child: Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: material.closeButtonTooltip,
                    onPressed: cancel,
                  ),
                  title: title,
                  actions: [save],
                ),
                body: SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.all(_padding),
                    children: [content],
                  ),
                ),
              ),
            ),
    );
  }
}
