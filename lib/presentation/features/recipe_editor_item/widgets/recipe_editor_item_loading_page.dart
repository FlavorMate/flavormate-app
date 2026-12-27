import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_error_page.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_loading_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shown until a page of the editor can fill its fields, or if loading the draft
/// failed.
class RecipeEditorItemLoadingPage extends StatelessWidget {
  final AsyncValue<Object?> state;

  const RecipeEditorItemLoadingPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (!state.hasError) return const FLoadingPage();

    return FErrorPage(
      onError: FEmptyMessage(
        title: context.l10n.recipe_editor_item_page__on_error,
        icon: IconConstants.errorIcon,
      ),
    );
  }
}
