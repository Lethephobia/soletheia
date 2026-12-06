import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../account.dart';
import '../l10n.dart';
import 'wallet_account_menu_view_model.dart';

class WalletAccountMenuHeader extends ConsumerWidget {
  const WalletAccountMenuHeader({
    super.key,
    this.shape,
    this.color,
  });

  final ShapeBorder? shape;
  final Color? color;
  static const _padding = EdgeInsets.all(16);
  static const _gap = SizedBox(width: 12);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(walletAccountMenuViewModelProvider);
    final address = state.address;
    if (address == null) return const SizedBox.shrink();
    final cluster = state.cluster;
    final encoded = address.toBase58();
    final theme = Theme.of(context);
    return Card.filled(
      color: color,
      margin: EdgeInsets.zero,
      shape: shape,
      child: Padding(
        padding: _padding,
        child: Row(
          children: [
            AccountAddressAvatar(address: address),
            _gap,
            Flexible(
              child: SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Tooltip(
                      triggerMode: TooltipTriggerMode.manual,
                      message: encoded,
                      excludeFromSemantics: true,
                      child: Text(
                        encoded,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (cluster != null)
                      Text(
                        clusterLabel(AppLocalizations.of(context), cluster),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
