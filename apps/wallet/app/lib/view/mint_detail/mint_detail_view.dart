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
    return TokenDetailScaffold(
      address: mint.address.value.toBase58(),
      leading: leading,
      progress: progress,
      title: AppLocalizations.of(context).mintDetailTitle,
      expandedHeight: _expandedHeight,
      flexibleTitle: MintDetailTitle(mint: mint, info: info),
      body: MintDetail(
        mint,
        titleName: info.name,
        symbol: info.symbol,
        artwork: info.image,
      ),
    );
  }
}
