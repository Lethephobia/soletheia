import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../view/token_list.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import '../account_tokens.dart';

class TokenListLayout extends StatefulWidget {
  const TokenListLayout({
    super.key,
    required this.navigator,
    required this.selectedMint,
    required this.selectedAssetId,
  });

  final Widget navigator;
  final String? selectedMint;
  final String? selectedAssetId;

  @override
  State<TokenListLayout> createState() => _TokenListLayoutState();
}

class _TokenListLayoutState extends State<TokenListLayout> {
  @override
  void didUpdateWidget(TokenListLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = DefaultTabController.of(context);
    if (widget.selectedAssetId != null &&
        widget.selectedAssetId != oldWidget.selectedAssetId) {
      controller.index = 1;
    } else if (widget.selectedMint != null &&
        widget.selectedMint != oldWidget.selectedMint) {
      controller.index = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scoped = AccountTokensShell.addressOf(context) != null;
    final l10n = AppLocalizations.of(context);
    return ListDetailLayout(
      title: scoped ? l10n.accountTokensTitle : l10n.tokenTitle,
      leading: scoped
          ? BackButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            )
          : null,
      actions: scoped ? const [] : const [WalletAccountMenuButton()],
      list: TokenListView(
        selectedMint: widget.selectedMint,
        selectedAssetId: widget.selectedAssetId,
      ),
      navigator: widget.navigator,
    );
  }
}
