import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _solanaPurple = Color(0xFF9945FF);
  static const _solanaGreen = Color(0xFF14F195);

  static ThemeData get dark {
    const variant = DynamicSchemeVariant.vibrant;
    final purple = ColorScheme.fromSeed(
      seedColor: _solanaPurple,
      brightness: Brightness.dark,
      dynamicSchemeVariant: variant,
    );
    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _solanaGreen,
        brightness: Brightness.dark,
        dynamicSchemeVariant: variant,
        tertiary: purple.primary,
        onTertiary: purple.onPrimary,
        tertiaryContainer: purple.primaryContainer,
        onTertiaryContainer: purple.onPrimaryContainer,
        tertiaryFixed: purple.primaryFixed,
        tertiaryFixedDim: purple.primaryFixedDim,
        onTertiaryFixed: purple.onPrimaryFixed,
        onTertiaryFixedVariant: purple.onPrimaryFixedVariant,
      ),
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
