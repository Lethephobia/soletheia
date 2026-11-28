import 'package:material_ui/material_ui.dart';

/// A card that opens a related token detail page.
class TokenDetailTile extends StatelessWidget {
  const TokenDetailTile({
    super.key,
    this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  );

  final Widget? leading;
  final Widget title;
  final Widget subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: _shape,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        onTap: onTap,
      ),
    );
  }
}
