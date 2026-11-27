import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/sample_nft.dart';
import '../../view/token_list.dart';

class TokenListLayout extends StatefulWidget {
  const TokenListLayout({
    super.key,
    required this.navigator,
    required this.selectedMint,
    required this.selectedSample,
  });

  final Widget navigator;
  final String? selectedMint;
  final SampleNft? selectedSample;

  @override
  State<TokenListLayout> createState() => _TokenListLayoutState();
}

class _TokenListLayoutState extends State<TokenListLayout> {
  static const _padding = 16.0;

  @override
  void didUpdateWidget(TokenListLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = DefaultTabController.of(context);
    if (widget.selectedSample != null &&
        widget.selectedSample != oldWidget.selectedSample) {
      controller.index = 1;
    } else if (widget.selectedMint != null &&
        widget.selectedMint != oldWidget.selectedMint) {
      controller.index = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return widget.navigator;
    }
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        notificationPredicate: (_) => false,
        automaticallyImplyLeading: false,
        title: Text(l10n.tokenTitle),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, _padding),
          child: Row(
            children: [
              ListPane(
                child: TokenListView(
                  selectedMint: widget.selectedMint,
                  selectedSample: widget.selectedSample,
                ),
              ),
              const SizedBox(width: _padding),
              Expanded(child: widget.navigator),
            ],
          ),
        ),
      ),
    );
  }
}
