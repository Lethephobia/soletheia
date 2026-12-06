import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'metadata_account_detail.dart';

class MetadataAccountDetailView extends StatelessWidget {
  const MetadataAccountDetailView({
    super.key,
    required this.account,
    this.leading,
    this.progress,
  });

  final TokenMetadataAccount account;
  final Widget? leading;
  final Widget? progress;

  @override
  Widget build(BuildContext context) {
    return TokenDetailScaffold(
      address: account.metadata.source.address.toBase58(),
      leading: leading,
      progress: progress,
      title: AppLocalizations.of(context).metadataAccountDetailTitle,
      body: MetadataAccountDetail(
        metadata: account.metadata,
        mint: account.mint,
      ),
    );
  }
}
