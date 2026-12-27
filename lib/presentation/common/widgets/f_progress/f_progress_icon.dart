import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_ring.dart';
import 'package:material_ui/material_ui.dart';

/// The icon of a button. Shows the progress in its place while its action is running.
class FProgressIcon extends StatelessWidget {
  final bool isRunning;
  final Widget icon;

  const FProgressIcon({
    super.key,
    required this.isRunning,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);

    return AnimatedSwitcher(
      duration: FSpring.effects.duration,
      child: isRunning
          ? FProgressRing(size: theme.size ?? 24, color: theme.color)
          : icon,
    );
  }
}
