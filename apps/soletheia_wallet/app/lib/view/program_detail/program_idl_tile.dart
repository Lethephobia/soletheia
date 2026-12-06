import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../routing/token_list.dart';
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
    if (idl == null && !result.hasError) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: _padding,
      child: TokenDetailSection(
        children: [
          if (result.hasError)
            LinearProgressIndicator(semanticsLabel: l10n.programIdlRetrying),
          if (idl != null)
            TokenDetailField(
              label: l10n.programDetailIdl,
              value: TokenDetailTile(
                leading: CircleAvatar(
                  radius: _avatarRadius,
                  backgroundColor: colors.surfaceContainerLowest,
                  foregroundColor: colors.onSurfaceVariant,
                  child: const Icon(Icons.data_object),
                ),
                title: Text(programIdlSourceLabel(l10n, idl.source)),
                subtitle: _address(idl.address.toBase58()),
                onTap: () => const ProgramIdlDetailRoute().goRelative(context),
              ),
            ),
        ],
      ),
    );
  }

  Widget _address(String address) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Tooltip(
        message: address,
        excludeFromSemantics: true,
        child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
