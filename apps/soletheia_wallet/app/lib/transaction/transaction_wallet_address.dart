import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_address_avatar.dart';
import '../responsive/detail_selection_area.dart';
import '../token/token_field_label.dart';

class TransactionWalletAddress extends StatelessWidget {
  const TransactionWalletAddress({
    super.key,
    required this.label,
    required this.address,
    this.avatar,
    this.name,
    this.nameSuffix,
    this.compactLabel = false,
    this.selectable = true,
    this.supportingText,
    this.trailing,
  });

  final String label;
  final AccountAddress? address;
  final Widget? avatar;
  final String? name;
  final String? nameSuffix;
  final bool compactLabel;
  final bool selectable;
  final String? supportingText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = name?.trim();
    final hasTitle = title != null && title.isNotEmpty;
    final hasHeader = hasTitle || nameSuffix != null;
    final text = Text(
      address?.toBase58() ?? '',
      style: hasHeader ? null : theme.textTheme.bodyLarge,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compactLabel)
          TokenFieldLabel(label)
        else ...[
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (address case final value?)
          Material(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            child: hasHeader
                ? ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: avatar ?? AccountAddressAvatar(address: value),
                    title: Row(
                      spacing: 8,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        if (hasTitle)
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (nameSuffix case final suffix?)
                          Text(
                            suffix,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    subtitle: selectable
                        ? DetailSelectionArea(child: text)
                        : text,
                    trailing: trailing,
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      spacing: 16,
                      children: [
                        avatar ?? AccountAddressAvatar(address: value),
                        Expanded(
                          child: selectable
                              ? DetailSelectionArea(child: text)
                              : text,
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
