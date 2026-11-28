import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'mint_detail.dart';
import 'mint_detail_view_model.dart';
import 'mint_detail_title.dart';

class MintDetailView extends ConsumerWidget {
  const MintDetailView({super.key, required this.mint});

  static const _expandedHeight = 136.0;

  final String mint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final description = ref.watch(mintDetailViewModelProvider(mint));
    return TokenDetailScaffold(
      mint: mint,
      expandedHeight: _expandedHeight,
      title: l10n.mintDetailTitle,
      flexibleTitleBuilder: (token, info) {
        return MintDetailTitle(mint: token.mintAccount, info: info);
      },
      sliverBuilder: (token, info) {
        return MintDetail(
          token.mintAccount,
          symbol: info.symbol,
          description: description,
        );
      },
    );
  }
}
