import 'package:collection/collection.dart';

/// The order the user chose for a list, while it is being saved.
///
/// It lets a provider show the new order at once, even if it is rebuilt with the old
/// data of the server in the meantime.
class PendingOrder {
  /// The number of order changes, to recognize the newest one.
  int _changes = 0;

  /// The ids in the chosen order. Null if it is saved.
  List<String>? _ids;

  /// Sorts [items] of the server by the chosen order. Items created meanwhile are last.
  List<T> apply<T>(List<T> items, String Function(T item) getId) {
    final ids = _ids;
    if (ids == null) return items;

    final positions = {for (final (index, id) in ids.indexed) id: index};

    final sorted = [...items];
    mergeSort(
      sorted,
      compare: (a, b) => (positions[getId(a)] ?? ids.length).compareTo(
        positions[getId(b)] ?? ids.length,
      ),
    );
    return sorted;
  }

  /// Keeps the order [ids] until [save] is done. If the newest change can't be saved,
  /// [undo] has to load the list again.
  Future<bool> save(
    List<String> ids, {
    required Future<bool> Function() save,
    required void Function() undo,
  }) async {
    _ids = ids;
    final change = ++_changes;

    bool saved = false;
    try {
      saved = await save();
    } finally {
      // Otherwise, a newer change is still being saved
      if (change == _changes) {
        _ids = null;
        if (!saved) undo();
      }
    }

    return saved;
  }
}
