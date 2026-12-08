import 'package:material_ui/material_ui.dart';

import 'program_idl_member.dart';

class ProgramIdlMemberList extends StatelessWidget {
  const ProgramIdlMemberList({super.key, required this.members});

  static const _gap = 2.0;
  static const _outerCorner = Radius.circular(16);

  final List<ProgramIdlMember> members;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        for (final (index, member) in members.indexed)
          Material(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(
              top: index == 0 ? _outerCorner : Radius.zero,
              bottom: index == members.length - 1 ? _outerCorner : Radius.zero,
            ),
            clipBehavior: Clip.antiAlias,
            child: member,
          ),
      ],
    );
  }
}
