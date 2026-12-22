import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_address_avatar.dart';
import '../../responsive.dart';
import '../../routing/transaction_history.dart';
import '../../token/token_account_avatar.dart';
import 'transaction_history_filter_options.dart';
import 'transaction_history_filter_view_model.dart';
import 'transaction_history_mint_view_model.dart';

class TransactionHistoryFilterChip extends ConsumerWidget {
  const TransactionHistoryFilterChip({super.key, required this.hasDetail});

  final bool hasDetail;

  static const _labelMaxWidth = 112.0;
  static const _iconSize = 18.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionHistoryFilterViewModelProvider);
    if (filter == null) return const SizedBox.shrink();
    final mint = filter.token?.mint;
    final avatar = mint == null
        ? AccountAddressAvatar(address: filter.owner)
        : TokenAccountAvatar(
            owner: filter.owner,
            info: ref.watch(transactionHistoryMintViewModelProvider(mint)),
          );

    void select(TokenAccount? account) {
      final model = ref.read(
        transactionHistoryFilterViewModelProvider.notifier,
      );
      if (model.select(account) && hasDetail) {
        const TransactionHistoryRoute().go(context);
      }
    }

    Widget chip(VoidCallback open) {
      return FilterChip(
        showCheckmark: false,
        avatarBoxConstraints: const BoxConstraints.tightFor(
          width: _iconSize,
          height: _iconSize,
        ),
        avatar: FittedBox(child: avatar),
        onSelected: (_) => open(),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _labelMaxWidth),
                child: Text(
                  filter.address.toBase58(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const Icon(Icons.arrow_drop_down, size: _iconSize),
          ],
        ),
      );
    }

    if (Bp.of(context) == Bp.compact) {
      return chip(() async {
        final action = await showModalBottomSheet<VoidCallback>(
          context: context,
          useRootNavigator: true,
          showDragHandle: true,
          builder: (sheetContext) {
            return SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: SingleChildScrollView(
                child: TransactionHistoryFilterOptions(
                  onSelected: (account) {
                    Navigator.pop(sheetContext, () => select(account));
                  },
                ),
              ),
            );
          },
        );
        if (context.mounted) action?.call();
      });
    }
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
      menuChildren: [
        SizedBox(
          width: 320,
          child: TransactionHistoryFilterOptions(onSelected: select),
        ),
      ],
      builder: (context, controller, _) {
        return chip(() {
          if (controller.isOpen) {
            controller.close();
          } else {
            controller.open();
          }
        });
      },
    );
  }
}
