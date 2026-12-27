import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:material_ui/material_ui.dart';

class FGuideCardAnimation extends StatelessWidget {
  final IconData icon;
  final double height;

  /// Until the card has arrived.
  static const _delay = Duration(milliseconds: 300);

  const FGuideCardAnimation({
    super.key,
    required this.icon,
    this.height = 64.0,
  });

  @override
  Widget build(BuildContext context) {
    final spring = FSpring.spatialFast;
    final duration = _delay + spring.duration;

    return SizedBox(
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: duration,
        curve: Interval(
          _delay.inMilliseconds / duration.inMilliseconds,
          1,
          curve: spring,
        ),
        builder: (context, value, child) => Transform.scale(
          scale: value,
          child: child,
        ),
        child: Icon(
          icon,
          size: height,
          color: context.colorScheme.primary,
        ),
      ),
    );
  }
}
