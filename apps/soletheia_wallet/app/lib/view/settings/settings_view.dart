import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/account_list.dart';
import '../../routing/root.dart';
import 'settings_list_tile.dart';

class SettingsView extends StatelessWidget {
  static const double _maxContentWidth = 560;
  static const double _contentPadding = 24;
  static const double _tileSpacing = 2;

  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.all(_contentPadding),
              children: [
                SettingsListTile(
                  icon: Icons.hub_outlined,
                  title: l10n.settingsRpcEndpointsLabel,
                  onTap: () => const RpcEndpointsRoute().goRelative(context),
                  isFirst: true,
                ),
                const SizedBox(height: _tileSpacing),
                SettingsListTile(
                  icon: Icons.account_balance_wallet_outlined,
                  title: l10n.settingsAccountsLabel,
                  onTap: () => const AccountListRoute().goRelative(context),
                ),
                const SizedBox(height: _tileSpacing),
                SettingsListTile(
                  icon: Icons.description_outlined,
                  title: MaterialLocalizations.of(context).licensesPageTitle,
                  isLast: true,
                  onTap: () => const LicensesRoute().goRelative(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
