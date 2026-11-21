import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';

class SolBalanceMenu extends StatelessWidget {
  const SolBalanceMenu({
    super.key,
    required this.lamports,
    required this.cluster,
  });

  final Lamports lamports;
  final Cluster cluster;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = [
      (
        icon: Icons.copy,
        label: l10n.solCopyLamports,
        message: l10n.solCopyLamportsPreview(lamports.value.toString()),
      ),
      (
        icon: Icons.open_in_new,
        label: l10n.solViewInExplorer,
        message: l10n.solExplorerPreview(clusterLabel(l10n, cluster)),
      ),
    ];
    void preview(String message) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    if (Bp.of(context) == Bp.compact) {
      return IconButton(
        icon: const Icon(Icons.more_vert),
        tooltip: l10n.solBalanceActions,
        onPressed: () async {
          final message = await showModalBottomSheet<String>(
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
                        onTap: () => Navigator.pop(context, action.message),
                      ),
                  ],
                ),
              );
            },
          );
          if (context.mounted && message != null) preview(message);
        },
      );
    }
    return MenuAnchor(
      menuChildren: [
        for (final action in actions)
          MenuItemButton(
            leadingIcon: Icon(action.icon),
            onPressed: () => preview(action.message),
            child: Text(action.label),
          ),
      ],
      builder: (context, controller, child) {
        return IconButton(
          icon: const Icon(Icons.more_vert),
          tooltip: l10n.solBalanceActions,
          onPressed: () {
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
