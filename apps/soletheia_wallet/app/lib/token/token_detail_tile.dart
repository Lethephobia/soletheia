import 'package:material_ui/material_ui.dart';

import '../responsive.dart';

/// A row in a group of related details.
class TokenDetailTile extends StatelessWidget {
  const TokenDetailTile({
    super.key,
    this.leading,
    required this.title,
    this.titleSuffix,
    this.wrapTitleSuffix = false,
    this.subtitle,
    this.trailing,
    required this.onTap,
    this.isFirst = true,
    this.isLast = true,
  });

  static const _outerCorner = Radius.circular(16);
  static const _titleSpacing = 8.0;

  final Widget? leading;
  final Widget title;
  final Widget? titleSuffix;
  final bool wrapTitleSuffix;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: isFirst ? _outerCorner : Radius.zero,
          bottom: isLast ? _outerCorner : Radius.zero,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: leading,
        title: switch (titleSuffix) {
          null => title,
          final suffix => LayoutBuilder(
            builder: (context, constraints) {
              final theme = Theme.of(context);
              final label = DefaultTextStyle.merge(
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: wrapTitleSuffix ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                child: suffix,
              );
              if (wrapTitleSuffix) {
                return WrappingTitle(title: title, suffix: label);
              }
              // Preserve the index and roles while leaving room for the name.
              final minNameWidth = (constraints.maxWidth * 0.4).clamp(
                0.0,
                48.0,
              );
              return Row(
                spacing: _titleSpacing,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(child: title),
                  ConstrainedBox(
                    constraints: constraints.loosen().deflate(
                      EdgeInsets.only(right: minNameWidth + _titleSpacing),
                    ),
                    child: label,
                  ),
                ],
              );
            },
          ),
        },
        subtitle: subtitle,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
