import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../program.dart';

class ProgramDetailTitle extends StatelessWidget {
  const ProgramDetailTitle({super.key, required this.name, required this.logo});

  static const _spacing = 12.0;

  final String name;
  final ProgramLogoUri? logo;

  @override
  Widget build(BuildContext context) {
    final title = Text(name, maxLines: 1, overflow: TextOverflow.ellipsis);
    final settings = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    if (settings == null || settings.currentExtent <= settings.minExtent) {
      return title;
    }
    return Row(
      spacing: _spacing,
      children: [
        ExcludeSemantics(child: ProgramAvatar(logo: logo)),
        Flexible(child: title),
      ],
    );
  }
}
