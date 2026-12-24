import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../nft/nft_account_artwork.dart';
import '../program/program_avatar.dart';
import '../token/sol_amount_label.dart';
import '../token/sol_avatar.dart';
import '../token/token_account_avatar.dart';
import '../token/token_avatar.dart';
import '../view/account_detail/account_detail_view_model.dart';
import '../view/program_detail/program_detail_view_model.dart';
import 'account_address_avatar.dart';
import 'account_type_label.dart';

class AccountSummaryCard extends ConsumerWidget {
  const AccountSummaryCard({super.key, required this.address, this.lamports});

  final AccountAddress address;
  final Lamports? lamports;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final key = address.toBase58();
    final state = ref.watch(accountDetailViewModelProvider(key));
    final account = state.account.asData?.value;
    final (kind, icon) = account == null
        ? (l10n.accountKindUnknown, Icons.search_off)
        : accountTypeLabel(l10n, account);
    final program = account is ProgramAccountVariant
        ? ref.watch(
            programDetailViewModelProvider(key)
                .select((state) => state.displayInfo),
          )
        : null;
    final (title, avatar) = switch (account) {
      ProgramAccountVariant() => (
        program?.name?.value ?? kind,
        ProgramAvatar(logo: program?.logo),
      ),
      SystemAccountVariant() => (
        kind,
        AccountAddressAvatar(address: address, radius: TokenAvatar.radius),
      ),
      DataAccountVariant(value: MplCoreAssetAccountVariant()) => (
        state.displayInfo.name?.value ??
            state.displayInfo.symbol?.value ??
            kind,
        NftAccountArtwork.thumbnail(state.displayInfo.image),
      ),
      DataAccountVariant(value: MintAccountVariant(:final value)) => (
        state.displayInfo.name?.value ??
            state.displayInfo.symbol?.value ??
            kind,
        (state.mint ?? value).isNonFungible
            ? NftAccountArtwork.thumbnail(state.displayInfo.image)
            : TokenAvatar(state.displayInfo),
      ),
      DataAccountVariant(value: TokenAccountVariant(:final value)) => (
        value.isAssociated ? l10n.tokenAccountDetailAssociatedTitle : kind,
        TokenAccountAvatar(
          owner: value.owner,
          info: state.displayInfo,
          isNonFungible: state.mint?.isNonFungible ?? false,
        ),
      ),
      _ => (
        kind,
        CircleAvatar(
          radius: TokenAvatar.radius,
          backgroundColor: account == null
              ? theme.colorScheme.surfaceContainerLowest
              : null,
          foregroundColor: account == null
              ? theme.colorScheme.onSurfaceVariant
              : null,
          child: Icon(icon),
        ),
      ),
    };
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Row(
              spacing: 10,
              children: [
                ExcludeSemantics(child: avatar),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        key,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (lamports case final amount?)
              Row(
                spacing: 10,
                children: [
                  const SolAvatar(),
                  Flexible(
                    child: SolAmountLabel(
                      lamports: amount,
                      amountStyle: theme.textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
