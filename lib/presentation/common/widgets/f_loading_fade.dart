import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:material_ui/material_ui.dart';

/// Fades its content in after a loading indicator was shown.
///
/// Content that is there from the beginning or only refreshed appears at once.
class FLoadingFade extends StatefulWidget {
  /// Whether [child] is the loading indicator.
  final bool isLoading;
  final Widget child;

  const FLoadingFade({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  State<FLoadingFade> createState() => _FLoadingFadeState();
}

class _FLoadingFadeState extends State<FLoadingFade>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: FSpring.effects.duration,
    value: 1,
  );

  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: FSpring.effects,
  );

  @override
  void didUpdateWidget(FLoadingFade oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isLoading) {
      _controller.value = 1;
    } else if (oldWidget.isLoading) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}
