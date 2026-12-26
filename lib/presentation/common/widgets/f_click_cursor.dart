import 'package:material_ui/material_ui.dart';

/// Shows the hand cursor above [child] on all platforms.
///
/// By default, [InkWell] only does this on the web. If it is part of a package, its
/// cursor can't be changed and wins over a [MouseRegion] around it, so this one lies in
/// front of it.
class FClickCursor extends StatelessWidget {
  final Widget child;

  const FClickCursor({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: .passthrough,
      clipBehavior: .none,
      children: [
        child,
        const Positioned.fill(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            // Hovering and taps still reach the child
            opaque: false,
          ),
        ),
      ],
    );
  }
}
