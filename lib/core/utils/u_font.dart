import 'dart:math';

import 'package:material_ui/material_ui.dart';

abstract class UFont {
  static double calcHeight(
    BuildContext context,
    String? label,
    TextStyle style, {
    double maxWidth = double.infinity,
    int? maxLines,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: label, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
      maxLines: maxLines,
    )..layout(maxWidth: maxWidth);

    return tp.height;
  }

  /// How much larger texts are than normal, but at least 1.
  static double getScale(BuildContext context) =>
      max(1, MediaQuery.textScalerOf(context).scale(14) / 14);

  /// The height of something that is [height] tall with normal text, of which
  /// [textHeight] grows with the text.
  static double scaleHeight(
    BuildContext context, {
    required double height,
    required double textHeight,
  }) => height + textHeight * (getScale(context) - 1);
}
