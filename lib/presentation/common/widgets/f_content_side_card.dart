import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/settings/p_settings_image_mode.dart';
import 'package:flavormate/core/utils/u_font.dart';
import 'package:flavormate/core/utils/u_image.dart';
import 'package:flavormate/data/models/shared/enums/image_resolution.dart';
import 'package:flavormate/presentation/common/widgets/f_image/f_image.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class FContentSideCard extends ConsumerWidget {
  static const double _height = 96;

  /// Dates need a second line with large text.
  static int _getSubtitleLines(BuildContext context) =>
      UFont.getScale(context) >= 1.3 ? 2 : 1;

  /// Has space for two lines for the title, and for the subtitle.
  static double getHeight(BuildContext context) {
    final scale = UFont.getScale(context);
    if (scale == 1) return _height;

    final textHeight = 2 * 24 + _getSubtitleLines(context) * 20;
    return 2 * PADDING + textHeight * scale;
  }

  final String title;
  final String? subtitle;

  final String? Function(ImageResolution)? imageSelector;

  final VoidCallback onTap;

  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  const FContentSideCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.imageSelector,
    required this.onTap,
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = M3ETheme.of(context).listTheme.cardList;

    final imageMode = ref.watch(pSettingsImageModeProvider);

    // Leaves more space for large text
    final imageWidth = UFont.getScale(context) >= 1.3 ? 96.0 : 128.0;

    final borderRadius = BorderRadius.only(
      topLeft: Radius.circular(topLeft ? theme.outerRadius : theme.innerRadius),
      topRight: Radius.circular(
        topRight ? theme.outerRadius : theme.innerRadius,
      ),
      bottomLeft: Radius.circular(
        bottomLeft ? theme.outerRadius : theme.innerRadius,
      ),
      bottomRight: Radius.circular(
        bottomRight ? theme.outerRadius : theme.innerRadius,
      ),
    );

    return SizedBox(
      height: getHeight(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final resolution = UImage.getResolution(
            ref,
            context,
            imageMode,
            imageWidth,
          );

          return M3ECard(
            elevation: 0,
            variant: .filled,
            borderRadius: borderRadius,
            color: context.colorScheme.surfaceContainer,
            onPressed: onTap,
            padding: .zero,
            child: Row(
              children: [
                SizedBox(
                  width: imageWidth,
                  height: double.infinity,
                  child: FImage(
                    imageSrc: imageSelector?.call(resolution),
                    type: .secure,
                    fit: .cover,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const .all(PADDING),
                    child: Column(
                      mainAxisAlignment: .center,
                      crossAxisAlignment: .start,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: .centerLeft,
                            child: FText(
                              title,
                              style: .bodyLarge,
                              color: .onPrimaryContainer,
                              fontRoundness: subtitle == null ? 0 : 100,
                              fontWeight: subtitle == null ? .normal : .w500,
                              textOverflow: .ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ),
                        ?subtitle?.let(
                          (it) => FText(
                            it,
                            style: .bodyMedium,
                            color: .onSurfaceVariant,
                            maxLines: _getSubtitleLines(context),
                            textOverflow: .ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
