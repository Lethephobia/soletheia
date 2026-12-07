import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'program_idl_json_view_model.dart';

class ProgramIdlJsonLines extends ConsumerWidget {
  const ProgramIdlJsonLines({super.key, required this.document});

  static const _padding = EdgeInsets.symmetric(horizontal: 12);
  final ProgramIdlJson document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'Menlo',
      fontFamilyFallback: const ['monospace'],
      color: theme.colorScheme.onSurface,
    );
    return switch (ref.watch(programIdlJsonViewModelProvider(document))) {
      AsyncLoading() || AsyncError() => const SliverToBoxAdapter(
        child: LinearProgressIndicator(),
      ),
      AsyncData(:final value) => SliverList.builder(
        itemCount: value.length,
        itemBuilder: (context, index) {
          return ColoredBox(
            color: theme.colorScheme.surfaceContainerLowest,
            child: Padding(
              padding: _padding,
              child: Text(value[index], style: style),
            ),
          );
        },
      ),
    };
  }
}
