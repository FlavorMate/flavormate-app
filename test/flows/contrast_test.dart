import 'package:flavormate/core/constants/color_constants.dart';
import 'package:flavormate/core/theme/enums/f_theme_tone.dart';
import 'package:flavormate/core/theme/models/f_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// What texts need according to WCAG. Icons need less.
const _text = 4.5;
const _icon = 3.0;

/// All colors that can be chosen on the theme page.
final _colors = <String, Color>{
  'flavormate': MiscColor.flavormate.color,
  for (final it in DefaultColor.values) it.name: it.color,
  for (final it in EventColor.values) it.name: it.color,
};

void main() {
  test('Names on the theme page are readable', () {
    for (final MapEntry(key: name, value: color) in _colors.entries) {
      expect(
        calcContrast(calcColorForText(color), color),
        greaterThanOrEqualTo(_text),
        reason: name,
      );
    }
  });

  for (final tone in FThemeTone.values) {
    for (final brightness in Brightness.values) {
      test('Texts are readable (${tone.name}, ${brightness.name})', () {
        for (final MapEntry(key: name, value: color) in _colors.entries) {
          final scheme = FTheme.createColorScheme(color, brightness, tone.tone);

          void check(String pair, Color a, Color b, double minimum) => expect(
            calcContrast(a, b),
            greaterThanOrEqualTo(minimum),
            reason: '$pair, $name',
          );

          for (final (background, it) in [
            ('surface', scheme.surface),
            ('surfaceContainer', scheme.surfaceContainer),
          ]) {
            check('Subtitle, $background', scheme.onSurfaceVariant, it, _text);
            check('Delete icon, $background', scheme.error, it, _icon);
          }
          check(
            'Error message',
            scheme.onErrorContainer,
            scheme.errorContainer,
            _text,
          );
        }
      });
    }
  }
}
