import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../program.dart';

class ProgramDetailTitle extends StatelessWidget {
  const ProgramDetailTitle({
    super.key,
    required this.name,
    required this.logo,
    this.subtitle,
  });

  static const _spacing = 12.0;

  final String name;
  final ProgramLogoUri? logo;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final title = Text(name, maxLines: 1, overflow: TextOverflow.ellipsis);
    final settings = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    if (settings == null || settings.currentExtent <= settings.minExtent) {
      return title;
    }
    final theme = Theme.of(context);
    return Row(
      spacing: _spacing,
      children: [
        ExcludeSemantics(child: ProgramAvatar(logo: logo)),
        Flexible(
          child: Column(
            spacing: 4,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              if (subtitle case final label?)
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
