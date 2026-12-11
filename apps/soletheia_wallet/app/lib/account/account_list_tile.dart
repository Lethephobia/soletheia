import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../program.dart';
import '../responsive.dart';
import '../routing/token_list.dart';
import '../token/token_account_avatar.dart';
import '../token/token_avatar.dart';
import '../token/token_detail_tile.dart';
import 'account_address_avatar.dart';
import 'account_list_tile_view_model.dart';
import 'account_type_label.dart';

class AccountListTile extends ConsumerWidget {
  const AccountListTile({
    super.key,
    required this.address,
    this.fallbackProgramName,
    this.isClosed = false,
    this.titleSuffix,
    this.trailing,
    this.isFirst = true,
    this.isLast = true,
  });

  static const _avatarRadius = 18.0;
  static const _titleSpacing = 8.0;

  final AccountAddress address;
  final ProgramName? fallbackProgramName;
  final bool isClosed;
  final String? titleSuffix;
  final Widget? trailing;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final key = address.toBase58();
    final state = isClosed
        ? null
        : ref.watch(accountListTileViewModelProvider(key));
    final account = state?.account;
    final (title, icon) = switch (account) {
      final account? => accountTypeLabel(l10n, account),
      null when isClosed => (l10n.accountKindClosed, Icons.archive_outlined),
      null when state?.isNotFound == true => (
        l10n.accountNotFound,
        Icons.search_off,
      ),
      null => (l10n.accountKindUnknown, Icons.tag),
    };
    final token = state?.token;
    final name = Text(
      switch (account) {
        ProgramAccountVariant() =>
          state?.program?.name?.value ?? fallbackProgramName?.value ?? title,
        DataAccountVariant(value: MintAccountVariant()) =>
          token?.name?.value ?? token?.symbol?.value ?? title,
        _ => title,
      },
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return TokenDetailTile(
      isFirst: isFirst,
      isLast: isLast,
      leading: switch (account) {
        _ when state?.isRetrying == true => SizedBox.square(
          dimension: 2 * _avatarRadius,
          child: DetailProgressIndicator(
            semanticsLabel: l10n.accountListTileRetrying,
          ),
        ),
        SystemAccountVariant() => AccountAddressAvatar(
          address: account.address,
          radius: _avatarRadius,
        ),
        ProgramAccountVariant() => ProgramAvatar(logo: state?.program?.logo),
        DataAccountVariant(value: MintAccountVariant()) when token != null =>
          TokenAvatar(token),
        DataAccountVariant(value: TokenAccountVariant(:final value)) =>
          TokenAccountAvatar(
            owner: value.owner,
            info: token ?? const TokenDisplayInfo(),
          ),
        null => CircleAvatar(
          radius: _avatarRadius,
          backgroundColor: colors.surfaceContainerLowest,
          foregroundColor: colors.onSurfaceVariant,
          child: Icon(icon),
        ),
        _ => CircleAvatar(radius: _avatarRadius, child: Icon(icon)),
      },
      title: switch (titleSuffix) {
        final suffix? => LayoutBuilder(
          builder: (context, constraints) {
            // Leave one em for the name's ellipsis before truncating the roles.
            final nameEm = MediaQuery.textScalerOf(context).scale(
              DefaultTextStyle.of(context).style.fontSize ?? 16,
            );
            final suffixConstraints = constraints.loosen().deflate(
              EdgeInsets.only(right: nameEm + _titleSpacing),
            );
            return Row(
              spacing: _titleSpacing,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(child: name),
                ConstrainedBox(
                  constraints: suffixConstraints,
                  child: Text(
                    suffix,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        null => name,
      },
      subtitle: Text(
        key,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: trailing,
      onTap: () => AccountDetailRoute.open(context, address),
    );
  }
}
