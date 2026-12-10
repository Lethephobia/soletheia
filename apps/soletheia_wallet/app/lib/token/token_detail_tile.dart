import 'package:material_ui/material_ui.dart';

/// A card that opens a related token detail page.
class TokenDetailTile extends StatelessWidget {
  const TokenDetailTile({
    super.key,
    this.leading,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.isThreeLine = false,
    required this.onTap,
    this.body,
    this.isFirst = true,
    this.isLast = true,
  });

  static const _outerCorner = Radius.circular(16);

  final Widget? leading;
  final Widget title;
  final Widget subtitle;
  final Widget? trailing;
  final bool isThreeLine;
  final VoidCallback onTap;
  final Widget? body;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tile = ListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      isThreeLine: isThreeLine,
      onTap: onTap,
    );
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: isFirst ? _outerCorner : Radius.zero,
          bottom: isLast ? _outerCorner : Radius.zero,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: body == null
          ? tile
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [tile, body!],
            ),
    );
  }
}
