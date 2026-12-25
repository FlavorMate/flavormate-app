import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/settings/p_settings_image_mode.dart';
import 'package:flavormate/core/utils/u_image.dart';
import 'package:flavormate/data/models/shared/enums/image_resolution.dart';
import 'package:flavormate/presentation/common/widgets/f_image/f_image.dart';
import 'package:flavormate/presentation/common/widgets/f_message/f_message.dart';
import 'package:flavormate/presentation/common/widgets/f_message/f_message_group.dart';
import 'package:flavormate/presentation/common/widgets/f_tap_overlay.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class FMessageLink extends ConsumerWidget implements FMessage {
  /// Null if there is no picture.
  final String Function(ImageResolution)? imageBuilder;
  final VoidCallback onTap;

  final String linkLabel;

  const FMessageLink({
    super.key,
    required this.linkLabel,
    required this.imageBuilder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageMode = ref.read(pSettingsImageModeProvider);
    return Container(
      color: context.colorScheme.surfaceContainer,
      constraints: const BoxConstraints(maxWidth: 300),
      child: Stack(
        children: [
          ExcludeSemantics(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final resolution = UImage.getResolution(
                  ref,
                  context,
                  imageMode,
                  constraints.maxWidth,
                );

                return Column(
                  children: [
                    if (imageBuilder != null)
                      FImage(
                        imageSrc: imageBuilder!.call(resolution),
                        type: .secure,
                      ),
                    Padding(
                      padding: const .all(PADDING / 2),
                      child: Row(
                        spacing: PADDING,
                        children: [
                          const Icon(Symbols.link_rounded),
                          Expanded(
                            child: FText(
                              linkLabel,
                              style: .bodyMedium,
                              fontWeight: .w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Positioned.fill(
            child: FTapOverlay(
              onTap: onTap,
              label: linkLabel,
              // A link is always the first message
              borderRadius: FMessageGroup.getRadius(
                isFirst: true,
                isLast: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
