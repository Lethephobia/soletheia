import 'package:application/program.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'program_idl_json_view.dart';
import 'program_idl_section.dart';

class ProgramIdlJsonSection extends StatelessWidget {
  const ProgramIdlJsonSection({super.key, required this.document});

  final ProgramIdlJson document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProgramIdlSection(
      title: l10n.programIdlJson,
      action: IconButton(
        tooltip: l10n.programIdlCopyJson,
        icon: const Icon(Icons.copy),
        onPressed: () => _copy(context),
      ),
      sliver: ProgramIdlJsonView(document: document),
    );
  }

  Future<void> _copy(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    var message = l10n.programIdlJsonCopied;
    try {
      await Clipboard.setData(ClipboardData(text: document.value));
    } on PlatformException {
      message = l10n.programIdlCopyJsonFailure;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
