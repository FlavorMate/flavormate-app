import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_debouncer.dart';
import 'package:flavormate/core/utils/u_riverpod.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_ingredient_group_dto.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_color.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_sortable_list/f_sortable_sliver_list.dart';
import 'package:flavormate/presentation/common/widgets/f_sortable_list/f_sortable_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_ingredient_groups_item/providers/p_recipe_editor_item_ingredient_groups_item.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/widgets/recipe_editor_item_loading_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemIngredientGroupsItemPage extends ConsumerStatefulWidget {
  const RecipeEditorItemIngredientGroupsItemPage({
    super.key,
    required this.draftId,
    required this.ingredientGroupId,
  });

  final String draftId;
  final String ingredientGroupId;

  PRecipeEditorItemIngredientGroupsItemProvider get provider =>
      pRecipeEditorItemIngredientGroupsItemProvider(draftId, ingredientGroupId);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemIngredientGroupsItemPageState();
}

class _RecipeEditorItemIngredientGroupsItemPageState
    extends ConsumerState<RecipeEditorItemIngredientGroupsItemPage>
    with FProgressMixin {
  final _scrollController = ScrollController();

  bool _ready = false;

  final _labelController = TextEditingController();
  final _labelDebounce = UDebouncer();

  List<RecipeDraftIngredientGroupItemDto> _ingredients = [];

  @override
  void initState() {
    URiverpod.listenManual(ref, widget.provider, (data) {
      if (!_ready) {
        _labelController.text = data.label ?? '';
        _ready = true;
      }

      _ingredients = data.ingredients;
    });

    super.initState();
  }

  @override
  void deactivate() {
    // Save what was typed just before leaving. In dispose, it's too late to use ref.
    _labelDebounce.flush();
    super.deactivate();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _labelController.dispose();
    _labelDebounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.provider);
    if (!_ready) {
      return RecipeEditorItemLoadingPage(state: state);
    } else {
      return Scaffold(
        appBar: FAppBar(
          scrollController: _scrollController,
          title: context
              .l10n
              .recipe_editor_item_ingredient_groups_item_page__title,
          actions: [
            FProgress(
              provider: widget.provider,
              color: context.colorScheme.onSurface,
              getProgress: (group) => group.validPercent,
            ),
            FSymbolButton(
              onPressed: deleteIngredient,
              label: context.l10n.btn_delete,
              icon: FProgressIcon(
                isRunning: isRunning('delete'),
                icon: Icon(
                  Symbols.delete_rounded,
                  color: context.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: M3EExtendedFab(
          icon: FProgressIcon(
            isRunning: isRunning('create'),
            icon: const Icon(Symbols.add_rounded),
          ),
          label: context
              .l10n
              .recipe_editor_item_ingredient_groups_item_page__add_ingredient,
          onPressed: createIngredient,
        ),
        body: SafeArea(
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              FConstrainedBoxSliver(
                maxWidth: FBreakpoint.smValue,
                padding: const .all(PADDING),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: FTextFormField(
                        controller: _labelController,
                        label: context
                            .l10n
                            .recipe_editor_item_ingredient_groups_item_page__label,
                        onChanged: setLabel,
                        clear: () => setLabel(''),
                      ),
                    ),
                    const FSizedBoxSliver(height: PADDING),
                    FSortableSliverList(
                      items: _ingredients,
                      onReorder: reorder,
                      itemBuilder: (ingredient, index) => FSortableTile(
                        key: ValueKey(ingredient.id),
                        index: index,
                        length: _ingredients.length,
                        onTap: () => openIngredient(ingredient.id),
                        label: ingredient.beautify,
                        trailing: FProgressColor(
                          state: ingredient.validPercent,
                          dynamicColors: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const FSizedBoxSliver(height: PADDING),
              const FSizedBoxSliver(height: kFabHeight),
            ],
          ),
        ),
      );
    }
  }

  void setLabel(String input) {
    _labelDebounce.run(() {
      ref.read(widget.provider.notifier).setLabel(input);
    });
  }

  /// If saving fails, `PSaveState` shows a message.
  void reorder(int oldIndex, int newIndex) {
    ref.read(widget.provider.notifier).reorder(oldIndex, newIndex);
  }

  void openIngredient(String id) {
    context.routes.recipeEditorItemIngredientGroupsItemIngredient(
      widget.draftId,
      widget.ingredientGroupId,
      id,
    );
  }

  void createIngredient() async {
    final id = await runWithProgress(
      'create',
      () => ref.read(widget.provider.notifier).createIngredient(),
    );

    if (!mounted || id == null) return;

    openIngredient(id);
  }

  void deleteIngredient() async {
    final response = await openConfirmDialog(
      context,
      title:
          context.l10n.recipe_editor_item_ingredient_groups_item_page__delete,
    );

    if (response != true || !mounted) return;
    // Saving a pending change would create the deleted item again
    _labelDebounce.cancel();

    final deleted = await runWithProgress(
      'delete',
      () => ref.read(widget.provider.notifier).delete(),
    );

    if (!mounted || deleted == null) return;
    if (deleted) context.pop();
  }
}
