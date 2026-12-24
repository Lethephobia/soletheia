import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class ProgramIdlReferenceAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ProgramIdlReferenceAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      notificationPredicate: (_) => false,
      leading: BackButton(
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
      ),
      title: Text(AppLocalizations.of(context).programIdlTitle),
    );
  }
}
