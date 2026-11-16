import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: Colors.deepPurple,
      appBarTheme: const AppBarThemeData(
        centerTitle: false,
        actionsPadding: EdgeInsetsDirectional.only(end: 8),
      ),
      inputDecorationTheme: const InputDecorationThemeData(
        border: OutlineInputBorder(),
      ),
    );

    return base.copyWith(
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
