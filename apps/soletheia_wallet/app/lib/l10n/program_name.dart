import 'package:application/token.dart';

import 'app_localizations.dart';
import 'token_program_label.dart';

String? programName(AppLocalizations l10n, String programId) {
  for (final program in TokenProgram.values) {
    if (program.programId == programId) return tokenProgramLabel(l10n, program);
  }
  if (programId == TokenMetadataSource.metaplexProgramId) {
    return l10n.programNameMetaplexTokenMetadata;
  }
  return null;
}
