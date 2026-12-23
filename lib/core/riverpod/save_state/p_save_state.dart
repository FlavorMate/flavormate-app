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

  @override
  SaveState build(String draftId) => .saved;

  /// Runs [save] and shows a message if it fails. Returns whether it succeeded.
  Future<bool> run(Future<ApiResponse<void>> Function() save) async {
    // A closing page also saves its changes, but providers can't be changed until the
    // widgets are built
    await Future<void>.value();

    if (_running == 0) _failed = false;
    _running++;
    state = .saving;

    bool succeeded = false;
    try {
      final response = await save();
      succeeded = !response.hasError;
    } finally {
      _running--;
      if (!succeeded) _failed = true;

      if (_running == 0) state = _failed ? .failed : .saved;
    }

    if (!succeeded) _showError();

    return succeeded;
  }

  void _showError() {
    final context = navigationKey.currentContext;
    if (context == null || !context.mounted) return;

    // Replace the last message, so that they don't pile up while typing
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    context.showErrorSnackBar(context.l10n.common__save_on_error);
  }
}
