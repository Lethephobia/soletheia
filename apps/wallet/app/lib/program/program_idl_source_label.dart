import 'package:application/program.dart';

import '../l10n.dart';

String programIdlSourceLabel(AppLocalizations l10n, ProgramIdlSource source) {
  return switch (source) {
    ProgramIdlSource.canonicalPmp => l10n.programIdlCanonicalPmp,
    ProgramIdlSource.foundationPmp => l10n.programIdlFoundationPmp,
    ProgramIdlSource.legacyAnchor => l10n.programIdlLegacyAnchor,
  };
}
