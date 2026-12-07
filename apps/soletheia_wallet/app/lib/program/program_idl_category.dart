import '../l10n.dart';

enum ProgramIdlCategory {
  instructions,
  accounts,
  types,
  events,
  errors;

  String kind(AppLocalizations l10n) {
    return switch (this) {
      instructions => l10n.programIdlInstructionKind,
      accounts => l10n.programIdlAccountKind,
      types => l10n.programIdlTypeKind,
      events => l10n.programIdlEventKind,
      errors => l10n.programIdlErrorKind,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      instructions => l10n.programIdlInstructions,
      accounts => l10n.programIdlAccounts,
      types => l10n.programIdlTypes,
      events => l10n.programIdlEvents,
      errors => l10n.programIdlErrors,
    };
  }
}
