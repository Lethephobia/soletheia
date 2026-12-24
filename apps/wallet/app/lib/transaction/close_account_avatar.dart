import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_address_avatar.dart';
import '../token/mint_display_info_view_model.dart';
import '../token/token_account_avatar.dart';

class CloseAccountAvatar extends ConsumerWidget {
  const CloseAccountAvatar({
    super.key,
    required this.account,
    required this.tokenOwners,
  });

  final TokenAccountAddress account;
  final Map<(MintAccountAddress, TokenAccountAddress), AccountAddress>
  tokenOwners;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The close authority can differ from the token account's owner.
    for (final MapEntry(key: (mint, address), value: owner)
        in tokenOwners.entries) {
      if (address == account) {
        return TokenAccountAvatar(
          owner: owner,
          info: ref.watch(mintDisplayInfoViewModelProvider(mint)),
        );
      }
    }
    return AccountAddressAvatar(address: account.value);
  }
}
