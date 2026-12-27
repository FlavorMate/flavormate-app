import 'dart:async';

import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a button show the progress of its action, instead of covering the page with a
/// loading dialog.
mixin FProgressMixin<W extends StatefulWidget> on State<W> {
  /// Most answers come faster. The progress would only flash.
  static const _delay = Duration(milliseconds: 150);

  Object? _running;
  bool _isVisible = false;

  /// Whether the button of [action] should show its progress, for example with
  /// [FProgressIcon].
  bool isRunning(Object action) => _isVisible && _running == action;

  /// Waits for [run]. Meanwhile, nothing can be tapped, and the page can't be left.
  ///
  /// Returns null if another action is still running or the widget is gone, or if [run]
  /// does.
  Future<T?> runWithProgress<T extends Object>(
    Object action,
    Future<T?> Function() run,
  ) async {
    if (_running != null) return null;
    _running = action;

    final timer = Timer(_delay, () {
      if (mounted) setState(() => _isVisible = true);
    });

    final navigator = Navigator.of(context, rootNavigator: true);
    final blocker = _BlockingRoute();
    unawaited(navigator.push(blocker));

    try {
      final result = await run();
      return mounted ? result : null;
    } finally {
      timer.cancel();
      // It may already be gone, for example after the session ended
      if (blocker.isActive) navigator.removeRoute(blocker);

      _running = null;
      if (mounted && _isVisible) setState(() => _isVisible = false);
    }
  }
}

/// Invisible, but catches everything, like the loading dialog.
class _BlockingRoute extends RawDialogRoute<void> {
  _BlockingRoute()
    : super(
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) =>
            const PopScope(canPop: false, child: SizedBox.expand()),
      );
}
