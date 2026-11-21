import 'package:application/account.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../network.dart';
import 'account_avatar.dart';

class AccountMenuHeader extends ConsumerWidget {
  const AccountMenuHeader({
    super.key,
    required this.address,
    this.shape,
    this.color,
  });

  final AccountAddress address;
  final ShapeBorder? shape;
  final Color? color;
  static const _padding = EdgeInsets.all(16);
  static const _gap = SizedBox(width: 12);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cluster = ref.watch(currentClusterProvider).value;
    final encoded = base58.encode(address.bytes);
    final theme = Theme.of(context);
    return Card.filled(
      color: color,
      margin: EdgeInsets.zero,
      shape: shape,
      child: Padding(
        padding: _padding,
        child: Row(
          children: [
            AccountAvatar(address: address),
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
