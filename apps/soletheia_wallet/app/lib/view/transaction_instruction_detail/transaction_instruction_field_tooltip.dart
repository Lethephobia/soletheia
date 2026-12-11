import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TransactionInstructionFieldTooltip extends StatelessWidget {
  const TransactionInstructionFieldTooltip({
    super.key,
    required this.name,
    required this.description,
  });

  final String name;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).transactionInstructionFieldHelp(name),
      child: Tooltip(
        richMessage: TextSpan(text: description),
        triggerMode: TooltipTriggerMode.longPress,
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          boxShadow: kElevationToShadow[2],
        ),
        textStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        child: Builder(
          builder: (context) {
            final tooltip = context.findAncestorStateOfType<TooltipState>();
            return Focus(
              onFocusChange: (focused) {
                if (focused) {
                  tooltip?.ensureTooltipVisible();
                } else {
                  Tooltip.dismissAllToolTips();
                }
              },
              child: SizedBox.square(
                dimension:
                    theme.materialTapTargetSize == MaterialTapTargetSize.padded
                    ? kMinInteractiveDimension
                    : 32,
                child: Icon(
                  Icons.info_outline,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
