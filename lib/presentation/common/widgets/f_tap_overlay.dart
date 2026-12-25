import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// Makes a picture react to touch, hovering and the keyboard.
///
/// [M3ECard] draws its feedback below its content, so pictures would hide it. Put
/// this at the end of a [Stack] instead. Screen readers read it as one button with
/// the [label], so exclude the texts below it.
class FTapOverlay extends StatelessWidget {
  final VoidCallback onTap;

  /// For screen readers.
  final String label;

  /// The shape of what lies below.
  final BorderRadius borderRadius;

  /// Has to stand out from what lies below.
  final Color? color;

  const FTapOverlay({
    super.key,
    required this.onTap,
    required this.label,
    this.borderRadius = .zero,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return M3ETappable(
      onTap: onTap,
      semanticLabel: label,
      materialInk: true,
      builder: (context, state) => M3EStateLayerOverlay(
        state: state,
        color: color ?? context.colorScheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        // Inside, as pictures are clipped
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: state.focused
                ? .all(color: context.colorScheme.secondary, width: 4)
                : null,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
