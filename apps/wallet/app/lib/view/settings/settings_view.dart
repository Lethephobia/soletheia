import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';
import '../../routing/settings.dart';
import 'settings_list_tile.dart';

class SettingsView extends StatelessWidget {
  static const double _maxContentWidth = 560;
  static const double _contentPadding = 24;
  static const double _tileSpacing = 2;

  const SettingsView({super.key, this.rpcEndpointsOpen = false});

  final bool rpcEndpointsOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final list = ListView(
      primary: wide ? false : null,
      padding: wide
          ? ListDetailPanes.listPadding
          : const EdgeInsets.all(_contentPadding),
      children: [
        SettingsListTile(
          icon: Icons.hub_outlined,
          title: l10n.settingsRpcEndpointsLabel,
          subtitle: l10n.settingsRpcEndpointsDescription,
          selected: rpcEndpointsOpen,
          onTap: () {
            if (!rpcEndpointsOpen) {
              const RpcEndpointsRoute().goRelative(context);
            }
          },
          isFirst: true,
        ),
        const SizedBox(height: _tileSpacing),
        SettingsListTile(
          icon: Icons.description_outlined,
          title: MaterialLocalizations.of(context).licensesPageTitle,
          subtitle: l10n.settingsLicensesDescription,
          isLast: true,
          onTap: () => const LicensesRoute().goRelative(context),
        ),
      ],
    );
    if (wide) return list;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: Text(l10n.settingsTitle),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: _maxContentWidth, child: list),
        ),
      ),
    );
  }
}
