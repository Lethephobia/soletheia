import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/token_list.dart';
import '../../token.dart';

class MintDetailTile extends StatelessWidget {
  const MintDetailTile({super.key, required this.mint, required this.info});

  final MintAccountAddress mint;
  final TokenDisplayInfo info;

  @override
  Widget build(BuildContext context) {
    final address = mint.value.toBase58();
    return TokenDetailTile(
      leading: TokenAvatar(info),
      title: Text(
        tokenDisplayName(mint, info),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => AccountDetailRoute.open(context, mint.value),
    );
  }
}
