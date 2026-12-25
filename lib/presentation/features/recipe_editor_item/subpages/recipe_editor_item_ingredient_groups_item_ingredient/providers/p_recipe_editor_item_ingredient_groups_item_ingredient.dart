import 'package:collection/collection.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/utils/u_double.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_ingredient_group_dto.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_ingredient_groups_item/providers/p_recipe_editor_item_ingredient_groups_item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_recipe_editor_item_ingredient_groups_item_ingredient.g.dart';

@riverpod
class PRecipeEditorItemIngredientGroupsItemIngredient
    extends _$PRecipeEditorItemIngredientGroupsItemIngredient {
  PRecipeEditorItemIngredientGroupsItemProvider get _parentProvider =>
      pRecipeEditorItemIngredientGroupsItemProvider(draftId, ingredientGroupId);

  Map<String, dynamic> get _baseForm => {'id': ingredientId};

  @override
  Future<RecipeDraftIngredientGroupItemDto> build(
    String draftId,
    String ingredientGroupId,
    String ingredientId,
  ) async {
    final previous = state.value;

    final ingredient = await ref.watch(
      _parentProvider.selectAsync(
        (group) =>
            group.ingredients.firstWhereOrNull((it) => it.id == ingredientId),
      ),
    );

    // After deleting the ingredient, its page is still open for a moment
    return ingredient ?? previous ?? (throw StateError('Unknown ingredient'));
  }

  Future<bool> setLabel(String label) async {
    final form = _baseForm;

    form['label'] = label.trimToNull;

    return await ref.read(_parentProvider.notifier).updateChild(form);
  }

  Future<bool> setAmount(String amount) async {
    final form = _baseForm;

    form['amount'] = UDouble.tryParsePositive(amount);

    return await ref.read(_parentProvider.notifier).updateChild(form);
  }

  Future<bool> setUnit(String? id) async {
    final form = _baseForm;

    form['unit'] = id.trimToNull;

    return await ref.read(_parentProvider.notifier).updateChild(form);
  }

  Future<bool> setNutrition(
    RecipeDraftIngredientGroupItemNutritionDto nutrition,
  ) async {
    final form = _baseForm;

    form['nutrition'] = nutrition.toMap();

    return await ref.read(_parentProvider.notifier).updateChild(form);
  }

  Future<bool> delete() async {
    final form = _baseForm;

    form['delete'] = true;

    return await ref
        .read(_parentProvider.notifier)
        .updateChild(form, retry: false);
  }
}
