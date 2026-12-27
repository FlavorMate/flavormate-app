import 'dart:async';

class UDebouncer {
  final Duration _duration;
  Timer? _timer;
  FutureOr<void> Function()? _action;

  UDebouncerState state = UDebouncerState.idle;

  UDebouncer({this._duration = const Duration(seconds: 1)});

  void run(FutureOr<void> Function() action) {
    state = UDebouncerState.pending;
    _action = action;
    _timer?.cancel();
    _timer = Timer(_duration, flush);
  }

  /// Runs the pending action now, if there is one.
  Future<void> flush() async {
    final action = _action;
    if (action == null) return;

    cancel();
    state = UDebouncerState.saving;
    await action.call();
    if (state == UDebouncerState.saving) state = UDebouncerState.idle;
  }

  /// Drops the pending action.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _action = null;
    state = UDebouncerState.idle;
  }

  void dispose() => cancel();
}

enum UDebouncerState { idle, pending, saving }
