import 'dart:ui';

import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:material_ui/material_ui.dart';

part 'f_text_color.dart';
part 'f_text_font_family.dart';
part 'f_text_style.dart';

class FText extends StatelessWidget {
  final String label;
  final FTextStyle style;
  final double? textHeight;
  final FTextColor? color;
  final TextAlign? textAlign;
  final TextOverflow? textOverflow;
  final FontWeight? fontWeight;
  final FTextFontFamily? fontFamily;
  final int? maxLines;

  final double? fontWidth;
  final double fontRoundness;

  final double? fontSize;

  const FText(
    this.label, {
    required this.style,
    this.textHeight,
    this.textAlign,
    this.color,
    this.textOverflow,
    this.fontWeight,
    this.fontFamily,
    this.maxLines,
    this.fontWidth,
    this.fontRoundness = 0,
    this.fontSize,
    super.key,
  });

  /// To measure the text.
  TextStyle? getStyle(BuildContext context) => style
      .geFTextStyle(context)
      ?.copyWith(
        color: color?.getThemeColor(context),
        height: textHeight,
        fontFamily: fontFamily?.geFTextFontFamily(),
        fontWeight: fontWeight,
        fontSize: fontSize,
        fontVariations: [
          ?fontWeight?.let((it) => FontVariation.weight(it.value.toDouble())),
          ?fontWidth?.let(FontVariation.width),
          FontVariation('ROND', clampDouble(fontRoundness, 0, 100)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      textAlign: textAlign,
      style: getStyle(context),
      overflow: textOverflow,
      maxLines: maxLines,
    );
  }
}
