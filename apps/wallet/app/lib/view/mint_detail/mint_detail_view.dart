import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'mint_detail.dart';
import 'mint_detail_title.dart';

class MintDetailView extends StatelessWidget {
  const MintDetailView({
    super.key,
    required this.mint,
    required this.info,
    this.leading,
    this.progress,
  });

  static const _expandedHeight = 136.0;

  final MintAccount mint;
  final TokenDisplayInfo info;
  final Widget? leading;
  final Widget? progress;

  @override
  Widget build(BuildContext context) {
    final name = info.name?.value;
    final symbol = info.symbol?.value;
    final title = mint.isNonFungible ? name ?? symbol : null;
    return TokenDetailScaffold(
      address: mint.address.value.toBase58(),
      leading: leading,
      progress: progress,
      title: title ?? AppLocalizations.of(context).mintDetailTitle,
      subtitle: mint.isNonFungible && title != symbol ? symbol : null,
      expandedHeight: mint.isNonFungible ? null : _expandedHeight,
      flexibleTitle: mint.isNonFungible
          ? null
          : MintDetailTitle(mint: mint, info: info),
      body: MintDetail(
        mint,
        titleName: info.name,
        symbol: info.symbol,
        artwork: info.image,
      ),
    );
  }
}
