import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

abstract class FTheme {
  static ColorScheme createColorScheme(
    Color color,
    Brightness brightness,
    FlexTones Function(Brightness) flextones,
  ) => SeedColorScheme.fromSeeds(
    primaryKey: color,
    respectMonochromeSeed: true,
    tones: flextones.call(brightness),
    brightness: brightness,
  );

  static ThemeData createTheme(
    Color color,
    Brightness brightness,
    FlexTones Function(Brightness) flextones,
  ) {
    final colorScheme = createColorScheme(color, brightness, flextones);

    return ThemeData(
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) =>
            const Icon(Icons.arrow_back_rounded),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        scrolledUnderElevation: 0,
      ),
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: 'GoogleSansFlex',
      snackBarTheme: const SnackBarThemeData(
        behavior: .floating,
        insetPadding: .fromLTRB(16, 8, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: M3EShapes.radiusExtraSmall,
        ),
      ),
    );
  }
}
