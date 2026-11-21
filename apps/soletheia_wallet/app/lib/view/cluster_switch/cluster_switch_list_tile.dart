import 'package:application/network.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class ClusterSwitchListTile extends StatelessWidget {
  const ClusterSwitchListTile({
    super.key,
    required this.cluster,
    required this.endpoint,
    required this.selected,
    required this.enabled,
  });

  static const _outer = Radius.circular(16);
  static const _inner = Radius.circular(4);

  final Cluster cluster;
  final RpcEndpoint endpoint;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SelectionArea(
      child: Material(
        borderRadius: selected
            ? const BorderRadius.all(_outer)
            : BorderRadius.vertical(
                top: cluster == Cluster.values.first ? _outer : _inner,
                bottom: cluster == Cluster.values.last ? _outer : _inner,
              ),
        clipBehavior: Clip.antiAlias,
        color: selected
            ? colors.secondaryContainer
            : colors.surfaceContainerHighest,
        child: RadioListTile<Cluster>(
          value: cluster,
          title: Text(clusterLabel(AppLocalizations.of(context), cluster)),
          subtitle: Text(
            endpoint.value.toString(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          controlAffinity: ListTileControlAffinity.leading,
          enabled: enabled,
        ),
      ),
    );
  }
}
