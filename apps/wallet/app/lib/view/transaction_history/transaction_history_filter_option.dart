import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../../responsive.dart';

class TransactionHistoryFilterOption extends StatelessWidget {
  const TransactionHistoryFilterOption({
    super.key,
    required this.avatar,
    required this.address,
    required this.selected,
    required this.onPressed,
    this.supportingText,
  });

  final Widget avatar;
  final AccountAddress address;
  final String? supportingText;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shape = theme.menuButtonTheme.style?.shape?.resolve({
      if (selected) WidgetState.selected,
    });
    final title = Text(
      address.toBase58(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final subtitle = switch (supportingText) {
      final text? => Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: selected
              ? colors.onTertiaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
      null => null,
    };
    final leading = SizedBox.square(
      dimension: 36,
      child: Center(child: selected ? const Icon(Icons.check) : avatar),
    );
    if (Bp.of(context) == Bp.compact) {
      return ListTile(
        shape: shape,
        leading: leading,
        title: title,
        subtitle: subtitle,
        selected: selected,
        selectedTileColor: colors.tertiaryContainer,
        selectedColor: colors.onTertiaryContainer,
        onTap: onPressed,
      );
    }
    return Semantics(
      selected: selected,
      child: MenuItemButton(
        style: MenuItemButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: shape,
          backgroundColor: selected ? colors.tertiaryContainer : null,
          foregroundColor: selected ? colors.onTertiaryContainer : null,
          iconColor: selected ? colors.onTertiaryContainer : null,
        ),
        leadingIcon: leading,
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [title, ?subtitle],
          ),
        ),
      ),
    );
  }
}
