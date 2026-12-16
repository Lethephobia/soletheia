import 'package:application/program.dart';

import '../l10n.dart';

String programIdlCategoryLabel(
  AppLocalizations l10n,
  ProgramIdlCategory category,
) {
  return switch (category) {
    ProgramIdlCategory.instructions => l10n.programIdlInstructions,
    ProgramIdlCategory.accounts => l10n.programIdlAccounts,
    ProgramIdlCategory.types => l10n.programIdlTypes,
    ProgramIdlCategory.events => l10n.programIdlEvents,
    ProgramIdlCategory.errors => l10n.programIdlErrors,
  };
}
