import 'dart:ui';

/// A value the user chose, which is already shown while it is being saved.
class UOptimisticValue<T> {
  /// Rebuilds the widget. Is also called after the widget was removed.
  final VoidCallback onChanged;

  UOptimisticValue(this.onChanged);

  /// The number of choices, to recognize the newest one.
  int _changes = 0;

  ({T value})? _chosen;

  /// The last saved choice, until the server returns it.
  ({T value})? _saved;

  bool _isSaving = false;

  /// The value of the server when it was last shown.
  late T _current;

  /// Returns the choice of the user, or [current] of the server if there is none.
  T resolve(T current) {
    // The server returned a new value, which is more recent than the choice
    if (_chosen != null && !_isSaving && current != _current) {
      _chosen = null;
      _saved = null;
    }
    _current = current;

    final chosen = _chosen;
    return chosen == null ? current : chosen.value;
  }

  /// Shows [value] at once. If [save] returns false, the last saved one returns.
  Future<bool> choose(T value, Future<bool> Function() save) async {
    final change = ++_changes;
    _chosen = (value: value);
    _isSaving = true;
    onChanged();

    bool saved = false;
    try {
      saved = await save();
    } finally {
      if (saved) _saved = (value: value);

      // Otherwise, a newer choice is still being saved
      if (change == _changes) {
        _isSaving = false;
        if (!saved) {
          _chosen = _saved;
          onChanged();
        }
      }
    }

    return saved;
  }
}
