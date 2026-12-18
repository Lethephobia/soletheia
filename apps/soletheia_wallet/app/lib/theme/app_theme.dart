import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: Colors.deepPurple,
      inputDecorationTheme: const InputDecorationThemeData(
        border: OutlineInputBorder(),
      ),
    );

    final background = base.colorScheme.surfaceContainer;
    return base.copyWith(
      scaffoldBackgroundColor: background,
      dialogTheme: const DialogThemeData(
        constraints: BoxConstraints(minWidth: 280, maxWidth: 560),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: background,
        centerTitle: false,
        actionsPadding: const EdgeInsetsDirectional.only(end: 8),
      ),
      navigationRailTheme: NavigationRailThemeData(backgroundColor: background),
      menuButtonTheme: const MenuButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            base.colorScheme.surfaceContainerLow,
          ),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(4)),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ),
      ),
      textTheme: GoogleFonts.notoSansJpTextTheme(base.textTheme),
      primaryTextTheme: GoogleFonts.notoSansJpTextTheme(base.primaryTextTheme),
    );
  }
}
