import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import 'program_idl_json_view_model.dart';

class ProgramIdlJsonLines extends ConsumerWidget {
  const ProgramIdlJsonLines({super.key, required this.document});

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
      AsyncLoading() || AsyncError(retrying: true) => SliverToBoxAdapter(
        child: DetailProgressIndicator(
          semanticsLabel: AppLocalizations.of(context).programIdlJsonFormatting,
        ),
      ),
      AsyncError() => SliverToBoxAdapter(
        child: Text(document.value, style: style),
      ),
      AsyncData(:final value) => SliverList.builder(
        itemCount: value.length,
        itemBuilder: (context, index) => Text(value[index], style: style),
      ),
    };
  }
}
