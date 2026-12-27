import 'package:flutter/physics.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// A spring of Material 3 Expressive for everything that needs a [Curve] and a
/// [duration].
///
/// If the device reduces motion, Flutter shortens these animations by itself. Only
/// scrolling needs [ESpringScroll].
class FSpring extends Curve {
  /// For position, size and shape. Swings a little past its target.
  static final spatial = FSpring(M3EMotion.expressiveSpatialDefault);

  /// Like [spatial], for small parts.
  static final spatialFast = FSpring(M3EMotion.expressiveSpatialFast);

  /// Like [spatial], for what must not move past its target, like whole pages.
  static final spatialCalm = FSpring(M3EMotion.aospSpatial);

  /// For colors and opacity.
  static final effects = FSpring(M3EMotion.effectsDefault);

  static const _tolerance = Tolerance(distance: 0.001, velocity: 0.01);

  final SpringSimulation _simulation;

  /// Until it doesn't visibly move anymore.
  late final Duration duration = _calcDuration();

  FSpring(M3ESpring spring)
    : _simulation = SpringSimulation(
        spring.toDescription(),
        0,
        1,
        0,
        tolerance: _tolerance,
      );

  @override
  double transformInternal(double t) =>
      _simulation.x(t * duration.inMilliseconds / 1000);

  Duration _calcDuration() {
    var milliseconds = 1;
    while (!_simulation.isDone(milliseconds / 1000)) {
      milliseconds++;
    }
    return Duration(milliseconds: milliseconds);
  }
}

extension ESpringScroll on ScrollController {
  void springTo(BuildContext context, double offset) {
    if (MediaQuery.disableAnimationsOf(context)) {
      jumpTo(offset);
    } else {
      final spring = FSpring.spatialCalm;
      animateTo(offset, duration: spring.duration, curve: spring);
    }
  }
}

extension ESpringPage on PageController {
  void springToPage(BuildContext context, int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      jumpToPage(page);
    } else {
      final spring = FSpring.spatialCalm;
      animateToPage(page, duration: spring.duration, curve: spring);
    }
  }
}
