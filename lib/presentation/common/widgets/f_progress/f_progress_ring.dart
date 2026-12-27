import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// A small progress ring for buttons. [M3ELoadingIndicator] is hard to recognize at
/// this size.
class FProgressRing extends StatelessWidget {
  final double size;
  final Color? color;

  const FProgressRing({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Padding(
        // Icons have the same space around them
        padding: .all(size / 12),
        child: M3EProgressIndicator.circular(
          color: color,
          // Otherwise, there is hardly anything to see at the start of each turn
          trackColor: color?.withValues(alpha: 0.3),
          strokeWidth: size / 8,
        ),
      ),
    );
  }
}
