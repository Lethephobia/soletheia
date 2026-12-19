import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_address_avatar.dart';
import '../responsive/detail_selection_area.dart';

class TransactionWalletAddress extends StatelessWidget {
  const TransactionWalletAddress({
    super.key,
    required this.label,
    required this.address,
    this.avatar,
    this.supportingText,
    this.trailing,
  });

  final String label;
  final AccountAddress? address;
  final Widget? avatar;
  final String? supportingText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (address case final value?)
          Material(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 16,
                children: [
                  avatar ?? AccountAddressAvatar(address: value),
                  Expanded(
                    child: DetailSelectionArea(
                      child: Text(
                        value.toBase58(),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          )
        else
          const Center(child: CircularProgressIndicator()),
        if (supportingText case final text?) ...[
          const SizedBox(height: 4),
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
