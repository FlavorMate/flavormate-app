import 'package:material_ui/material_ui.dart';

/// Lets a small button react to taps right next to it, too.
///
/// Material recommends at least 48 × 48. [M3EIconButton] only reserves that
/// space, but doesn't react to taps in it.
class FTapTarget extends StatelessWidget {
  static const double size = 48;

  final VoidCallback? onTap;

  /// Handles taps on itself with the same action as [onTap].
  final Widget child;

  const FTapTarget({super.key, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: MouseRegion(
        cursor: onTap == null ? .defer : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: .opaque,
          excludeFromSemantics: true,
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
