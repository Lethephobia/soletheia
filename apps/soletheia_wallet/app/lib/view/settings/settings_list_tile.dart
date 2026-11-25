import 'package:material_ui/material_ui.dart';

class SettingsListTile extends StatelessWidget {
  static const double _outerCornerRadius = 16;
  static const double _innerCornerRadius = 4;

  const SettingsListTile({
    super.key,
    this.icon,
    this.trailingIcon = Icons.chevron_right,
    required this.title,
    this.subtitle,
    this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  final IconData? icon;
  final IconData trailingIcon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(isFirst ? _outerCornerRadius : _innerCornerRadius),
        bottom: Radius.circular(
          isLast ? _outerCornerRadius : _innerCornerRadius,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: icon == null ? null : Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: onTap == null ? null : Icon(trailingIcon),
        enabled: onTap != null,
        onTap: onTap,
      ),
    );
  }
}
