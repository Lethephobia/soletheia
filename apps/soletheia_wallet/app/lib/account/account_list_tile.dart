import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../program.dart';
import '../routing/token_list.dart';
import '../token/token_detail_tile.dart';
import 'account.dart';
import 'account_address_avatar.dart';
import 'account_type_label.dart';

class AccountListTile extends ConsumerWidget {
  const AccountListTile({
    super.key,
    required this.address,
    this.isFirst = true,
    this.isLast = true,
  });

  static const _avatarRadius = 18.0;
  final AccountAddress address;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final key = address.toBase58();
    final state = ref.watch(accountProvider(key));
    final (title, icon) = switch (state) {
      AsyncData(value: final account?) => accountTypeLabel(l10n, account),
      AsyncData() => (l10n.accountNotFound, Icons.search_off),
      AsyncLoading() => (l10n.accountKindUnknown, Icons.tag),
      AsyncError() => (l10n.accountReadFailure, Icons.error_outline),
    };
    final account = state.asData?.value;
    final info = account is ProgramAccountVariant
        ? ref.watch(programDisplayInfoProvider(key))
        : null;
    return TokenDetailTile(
      isFirst: isFirst,
      isLast: isLast,
      leading: switch (account) {
        SystemAccountVariant() => AccountAddressAvatar(
          address: account.address,
          radius: _avatarRadius,
        ),
        ProgramAccountVariant() => ProgramAvatar(logo: info?.logo),
        null => CircleAvatar(
          radius: _avatarRadius,
          backgroundColor: colors.surfaceContainerLowest,
          foregroundColor: colors.onSurfaceVariant,
          child: Icon(icon),
        ),
        _ => CircleAvatar(radius: _avatarRadius, child: Icon(icon)),
      },
      title: Text(
        info?.name?.value ?? title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Tooltip(
          message: key,
          excludeFromSemantics: true,
          child: Text(key, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
      onTap: () => AccountDetailRoute.open(context, address),
    );
  }
}
