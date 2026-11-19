import 'package:application/token.dart';

import 'app_localizations.dart';

String tokenProgramLabel(AppLocalizations l10n, TokenProgram program) {
  return switch (program) {
    TokenProgram.original => l10n.tokenProgramOriginal,
    TokenProgram.token2022 => l10n.tokenProgram2022,
  };
}
