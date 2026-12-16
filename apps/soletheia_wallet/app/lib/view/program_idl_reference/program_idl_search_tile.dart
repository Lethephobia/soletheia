import 'package:material_ui/material_ui.dart';

class ProgramIdlSearchTile extends StatelessWidget {
  const ProgramIdlSearchTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.errorCode,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final int? errorCode;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: icon == null ? null : Icon(icon),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: switch (subtitle) {
        final text? => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        null => null,
      },
      trailing: errorCode == null ? null : Text(errorCode.toString()),
      onTap: onTap,
    );
  }
}
