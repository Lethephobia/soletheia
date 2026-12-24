import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import '../../routing/program_idl_reference.dart';
import '../../token.dart';
import 'program_detail_view_model.dart';

class ProgramIdlTile extends ConsumerWidget {
  const ProgramIdlTile({super.key, required this.programId});

  static const _padding = EdgeInsets.only(top: 12);
  static const _avatarRadius = 18.0;

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(
      programDetailViewModelProvider(programId).select((state) => state.idl),
    );
    final l10n = AppLocalizations.of(context);
    final idl = switch (result) {
      AsyncLoading() => null,
      AsyncError(:final value) || AsyncData(:final value) => value,
    };
    final isRetrying =
        result is AsyncError &&
        !result.isLoading &&
        result.error is ProgramIdlReaderException;
    if (idl == null && !isRetrying) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final progress = DetailProgressIndicator(
      semanticsLabel: l10n.programIdlRetrying,
    );
    return Padding(
      padding: _padding,
      child: idl == null
          ? progress
          : TokenDetailField(
              label: l10n.programDetailIdl,
              value: TokenDetailTile(
                leading: isRetrying
                    ? SizedBox.square(
                        dimension: 2 * _avatarRadius,
                        child: progress,
                      )
                    : CircleAvatar(
                        radius: _avatarRadius,
                        backgroundColor: colors.surfaceContainerLowest,
                        foregroundColor: colors.onSurfaceVariant,
                        child: const Icon(Icons.data_object),
                      ),
                title: Text(programIdlSourceLabel(l10n, idl.source)),
                subtitle: Text(
                  idl.address.toBase58(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  const ProgramIdlReferenceRoute().goRelative(context);
                },
              ),
            ),
    );
  }
}
