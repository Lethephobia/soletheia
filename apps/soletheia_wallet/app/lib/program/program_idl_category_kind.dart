import 'package:application/program.dart';

import '../l10n.dart';

String programIdlCategoryKind(
  AppLocalizations l10n,
  ProgramIdlCategory category,
) {
  return switch (category) {
    ProgramIdlCategory.instructions => l10n.programIdlInstructionKind,
    ProgramIdlCategory.accounts => l10n.programIdlAccountKind,
    ProgramIdlCategory.types => l10n.programIdlTypeKind,
    ProgramIdlCategory.events => l10n.programIdlEventKind,
    ProgramIdlCategory.errors => l10n.programIdlErrorKind,
  };
}
