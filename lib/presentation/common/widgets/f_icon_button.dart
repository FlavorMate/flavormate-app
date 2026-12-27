import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:flavormate/presentation/common/widgets/f_tap_target.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class FIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;

  final String? label;

  /// The name of a button without a [label].
  final String? tooltip;
  final double? width;
  final double height;

  const FIconButton({
    required this.onPressed,
    required this.icon,
    this.label,
    this.tooltip,
    this.height = 40,
    this.width,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      return FTapTarget(
        onTap: onPressed,
        child: M3EIconButton(
          variant: .filled,
          tooltip: tooltip,
          icon: Icon(
            icon,
            color: FTextColor.filledButton.getThemeColor(context),
          ),
          onPressed: onPressed,
        ),
      );
    } else {
      return SizedBox(
        width: width,
        child: M3EButton(
          onPressed: onPressed,
          decoration: width?.let(
            (it) => .styleFrom(minimumSize: .new(it, height)),
          ),
          child: Row(
            mainAxisSize: .min,
            spacing: PADDING / 2,
            children: [
              Icon(icon),
              Flexible(child: Text(label!, textAlign: TextAlign.center)),
            ],
          ),
        ),
      );
    }
  }
}
