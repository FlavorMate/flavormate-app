import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_riverpod.dart';
import 'package:flavormate/presentation/common/dialogs/f_publish_conflict_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_recipe/widgets/f_recipe.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_page.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_preview/providers/p_recipe_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemPreviewPage extends ConsumerStatefulWidget {
  final String draftId;

  const RecipeEditorItemPreviewPage({required this.draftId, super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorPreviewPageState();

  PRecipeEditorPreviewPageProvider get provider =>
      pRecipeEditorPreviewPageProvider(draftId);
}

class _RecipeEditorPreviewPageState
    extends ConsumerState<RecipeEditorItemPreviewPage> {
  final _controller = ScrollController();

  double defaultAmount = -1;
  double newAmount = -1;

  double get amountFactor => newAmount / defaultAmount;

  @override
  void initState() {
    super.initState();
    URiverpod.listenManual(ref, widget.provider, (data) {
      defaultAmount = data.serving.amount;
      newAmount = data.serving.amount;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FProviderPage(
      provider: widget.provider,
      appBarBuilder: (_, _) => FAppBar(
        scrollController: _controller,
        title: context.l10n.recipe_editor_item_preview_page__title,
      ),
      floatingActionButtonBuilder: (_, _) => M3EFab(
        size: .regular,
        onPressed: uploadRecipe,
        tooltip: context.l10n.btn_publish,
        icon: const Icon(Symbols.upload_rounded),
      ),
      builder: (context, data) => FRecipe(
        recipe: data,
        enableBookmark: false,
        enableBring: false,
        enableReview: false,
        readOnly: true,
        hasFab: true,
        showAllFiles: () =>
            context.routes.recipeEditorItemPreviewFiles(data.id),
        controller: _controller,
      ),
      onError: FEmptyMessage(
        title: context.l10n.recipe_editor_item_preview_page__on_error,
        icon: IconConstants.errorIcon,
      ),
    );
  }

  Future<void> uploadRecipe({bool force = false}) async {
    context.showLoadingDialog();

    final response = await ref
        .read(widget.provider.notifier)
        .upload(force: force);

    if (!mounted) return;
    context.pop();

    if (!force && response.error?.statusCode == 409) {
      await handleConflict();
    } else if (response.hasError) {
      context.showErrorSnackBar(
        context.l10n.recipe_editor_item_preview_page__upload_failure,
      );
    } else {
      context.routes.home(replace: true);
      context.showTextSnackBar(
        context.l10n.recipe_editor_item_preview_page__upload_success,
      );
    }
  }

  Future<void> handleConflict() async {
    final action = await FPublishConflictDialog.openDialog(context);

    if (!mounted) return;

    switch (action) {
      case .publishAnyway:
        await uploadRecipe(force: true);
      case .deleteDraft:
        await deleteDraft();
      case null:
        break;
    }
  }

  Future<void> deleteDraft() async {
    context.showLoadingDialog();

    final response = await ref.read(widget.provider.notifier).delete();

    if (!mounted) return;
    context.pop();

    if (response.hasError) {
      context.showErrorSnackBar(context.l10n.recipe_editor_page__delete_error);
    } else {
      context.routes.home(replace: true);
      context.showTextSnackBar(context.l10n.recipe_editor_page__delete_success);
    }
  }
}
