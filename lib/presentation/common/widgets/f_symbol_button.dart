import 'package:flavormate/presentation/common/widgets/f_tap_target.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// A button that only consists of a symbol.
///
/// [M3EIconButton] has separate nodes for its name and for tapping it, so screen
/// readers would find a button without a name. This one joins them.
class FSymbolButton extends StatelessWidget {
  final Widget icon;

  /// For screen readers, and shown when hovering or holding the button.
  final String label;

  /// Turn this off if holding the button does something else.
  final bool showTooltip;

  final VoidCallback? onPressed;

  final M3EIconButtonDecoration? decoration;

  const FSymbolButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.showTooltip = true,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return FTapTarget(
      onTap: onPressed,
      child: M3EIconButton(
        variant: .standard,
        icon: icon,
        tooltip: showTooltip ? label : null,
        semanticLabel: label,
        onPressed: onPressed,
        decoration: decoration,
      ),
    );
  }
}
