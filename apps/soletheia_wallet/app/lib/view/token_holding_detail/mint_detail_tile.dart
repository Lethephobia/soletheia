import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/token_list.dart';
import '../../token.dart';

class MintDetailTile extends StatelessWidget {
  const MintDetailTile({super.key, required this.mint, required this.info});

  static const _radius = BorderRadius.all(Radius.circular(16));

  final MintAccountAddress mint;
  final TokenDisplayInfo info;

  @override
  Widget build(BuildContext context) {
    final address = base58.encode(mint.value.bytes);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: _radius,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: TokenAvatar(info),
        title: Text(
          tokenDisplayName(mint, info),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => MintDetailRoute(mint: address).go(context),
      ),
    );
  }
}
