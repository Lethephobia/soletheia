import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'chip_border.dart';

abstract final class AppTheme {
  static const _solanaPurple = Color(0xFF9945FF);
  static const _solanaGreen = Color(0xFF14F195);

  static Color menuBackgroundColor(BuildContext context) {
    return MenuTheme.of(context).style?.backgroundColor?.resolve(const {}) ??
        Theme.of(context).colorScheme.surfaceContainer;
  }

  // Flutter's default Autocomplete options use a canvas Material.
  static ThemeData autocomplete(BuildContext context) {
    return Theme.of(context)
        .copyWith(canvasColor: menuBackgroundColor(context));
  }

  static ThemeData get dark {
    const variant = DynamicSchemeVariant.vibrant;
    final purple = ColorScheme.fromSeed(
      seedColor: _solanaPurple,
      brightness: Brightness.dark,
      dynamicSchemeVariant: variant,
      // Keep selected menu items distinct even on surfaceContainerHighest.
      contrastLevel: 0.35,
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
      chipTheme: ChipThemeData(
        shape: const WidgetStateOutlinedBorder.fromMap({
          WidgetState.selected: StadiumBorder(),
          WidgetState.any: ChipBorder(),
        }),
        side: WidgetStateBorderSide.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? BorderSide.none : null,
        ),
        padding: const EdgeInsets.all(4),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        pressElevation: 0,
      ),
      menuButtonTheme: const MenuButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.fromMap({
            WidgetState.selected: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            WidgetState.any: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          }),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            base.colorScheme.surfaceContainerHighest,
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
