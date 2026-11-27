import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../network.dart';
import '../../responsive.dart';
import 'rpc_endpoint_edit_status.dart';
import 'rpc_endpoint_edit_view_model.dart';

class RpcEndpointEditView extends ConsumerStatefulWidget {
  const RpcEndpointEditView({super.key, required this.cluster});

  final Cluster cluster;

  @override
  ConsumerState<RpcEndpointEditView> createState() {
    return _RpcEndpointEditViewState();
  }
}

class _RpcEndpointEditViewState extends ConsumerState<RpcEndpointEditView> {
  static const _padding = 24.0;
  static const _maxWidth = 480.0;
  String? _draft;

  @override
  Widget build(BuildContext context) {
    final cluster = widget.cluster;
    final provider = rpcEndpointEditViewModelProvider(cluster);
    final status = ref.watch(provider);
    final busy = status == RpcEndpointEditStatus.saving;
    final endpoints = ref.watch(rpcEndpointsProvider);
    final current = endpoints.value?[cluster]?.value.toString();
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    ref.listen(provider, (_, next) {
      if (next == RpcEndpointEditStatus.saved) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.rpcEndpointSaved)));
        Navigator.of(context).pop();
      }
    });
    final save = TextButton(
      onPressed: busy || current == null
          ? null
          : () => ref.read(provider.notifier).save(_draft ?? current),
      child: Text(l10n.rpcEndpointSaveLabel),
    );
    final cancel = busy ? null : () => Navigator.of(context).maybePop();
    final field = switch (endpoints) {
      AsyncData() => TextFormField(
        initialValue: _draft ?? current,
        enabled: !busy,
        keyboardType: TextInputType.url,
        autocorrect: false,
        enableSuggestions: false,
        onChanged: (value) {
          setState(() => _draft = value);
        },
        decoration: InputDecoration(
          labelText: l10n.rpcEndpointLabel,
          helperText: clusterLabel(l10n, cluster),
          errorMaxLines: 3,
          errorText: switch (status) {
            RpcEndpointEditStatus.invalid => l10n.rpcEndpointInvalid,
            RpcEndpointEditStatus.mismatch => l10n.rpcEndpointMismatch,
            RpcEndpointEditStatus.unavailable => l10n.rpcEndpointUnavailable,
            RpcEndpointEditStatus.failed => l10n.rpcEndpointSaveFailure,
            _ => null,
          },
        ),
      ),
      AsyncError() => Text(l10n.rpcEndpointsLoadFailure),
      AsyncLoading() => const LinearProgressIndicator(),
    };
    final title = Text(l10n.rpcEndpointEditTitle);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [if (busy) const LinearProgressIndicator(), field],
    );
    return DiscardChangesScope(
      hasChanges: _draft != null && _draft != current,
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
