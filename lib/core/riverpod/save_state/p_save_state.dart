import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/navigation/p_go_router.dart';
import 'package:flavormate/core/riverpod/save_state/save_state.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_save_state.g.dart';

/// Whether the changes of a draft are saved.
///
/// Stays alive, because changes are also saved while their page is closing.
@Riverpod(keepAlive: true)
class PSaveState extends _$PSaveState {
  int _running = 0;
  bool _failed = false;

  /// Completes when the previous changes were sent.
  Future<void> _previous = Future.value();

  /// Typed values that couldn't be saved, but are still shown in their fields.
  final _unsaved = <Map<String, dynamic>>[];

  @override
  SaveState build(String draftId) => .saved;

  /// Sends [form] with [save] and shows a message if it fails. Returns whether it
  /// succeeded.
  ///
  /// With [retry], a failed [form] is sent again after the next successful one. Don't
  /// use it for changes the user repeats, such as adding an ingredient.
  Future<bool> run(
    Map<String, dynamic> form,
    Future<ApiResponse<void>> Function(Map<String, dynamic> form) save, {
    required bool retry,
  }) async {
    // A closing page also saves its changes, but providers can't be changed until the
    // widgets are built
    await Future<void>.value();

    if (_running == 0) _failed = false;
    _running++;
    state = .saving;

    // One after another, so that an older value never replaces a newer one
    final result = _previous.then((_) => _send(form, save, retry: retry));
    _previous = result.then((_) {}, onError: (_) {});

    bool succeeded = false;
    try {
      succeeded = await result;
    } finally {
      _running--;
      if (!succeeded) _failed = true;

      if (_running == 0) {
        state = _failed || _unsaved.isNotEmpty ? .failed : .saved;
      }
    }

    if (!succeeded) _showError();

    return succeeded;
  }

  Future<bool> _send(
    Map<String, dynamic> form,
    Future<ApiResponse<void>> Function(Map<String, dynamic> form) save, {
    required bool retry,
  }) async {
    final response = await save(form);

    if (response.hasError) {
      if (retry) {
        _removeReplaced(form);
        _unsaved.add(form);
      }
      return false;
    }

    _removeReplaced(form);
    for (final unsaved in _unsaved.toList()) {
      final response = await save(unsaved);
      if (!response.hasError) _unsaved.remove(unsaved);
    }

    return true;
  }

  /// Forgets unsaved values that [form] replaces or whose row it deletes.
  void _removeReplaced(Map<String, dynamic> form) {
    final replaced = _fields(form);

    _unsaved.removeWhere(
      (unsaved) => _fields(unsaved).every(
        (field) => replaced.any(
          (it) => field == it || field.startsWith('$it.'),
        ),
      ),
    );
  }

  /// The changed fields, for example `.serving.amount` or
  /// `.ingredientGroups.<id>.label`. A deleted row is a field itself.
  static Set<String> _fields(Object? value, [String path = '']) {
    return switch (value) {
      {'delete': true} => {path},
      final Map<String, dynamic> form => {
        for (final MapEntry(:key, :value) in form.entries)
          if (key != 'id') ..._fields(value, '$path.$key'),
      },
      final List<Map<String, dynamic>> rows => {
        for (final row in rows) ..._fields(row, '$path.${row['id']}'),
      },
      _ => {path},
    };
  }

  void _showError() {
    final context = navigationKey.currentContext;
    if (context == null || !context.mounted) return;

    // Replace the last message, so that they don't pile up while typing
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    context.showErrorSnackBar(context.l10n.common__save_on_error);
  }
}
