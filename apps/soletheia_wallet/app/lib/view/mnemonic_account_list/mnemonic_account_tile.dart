import 'package:application/account.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_avatar.dart';
import '../../routing/account_list.dart';
import '../account_detail/account_detail_hero.dart';

class MnemonicAccountTile extends StatelessWidget {
  const MnemonicAccountTile({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final address = base58.encode(account.address.bytes);
    return AccountDetailHero(
      address: address,
      child: ListTile(
        leading: AccountAvatar(address: account.address),
        title: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(account.mnemonicDerivation!.derivationPath.value),
        onTap: () => AccountDetailRoute(address: address).goRelative(context),
      ),
    );
  }
}
