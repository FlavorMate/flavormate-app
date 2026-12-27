import 'package:collection/collection.dart';
import 'package:flavormate/core/extensions/e_list.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/riverpod/pending_order/pending_order.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_ingredient_group_dto.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_ingredient_groups/providers/p_recipe_editor_item_instruction_groups.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'p_recipe_editor_item_ingredient_groups_item.g.dart';

@riverpod
class PRecipeEditorItemIngredientGroupsItem
    extends _$PRecipeEditorItemIngredientGroupsItem {
  PRecipeEditorItemIngredientGroupsProvider get _parentProvider =>
      pRecipeEditorItemIngredientGroupsProvider(draftId);

  Map<String, dynamic> get _baseForm => {'id': ingredientGroupId};

  final _order = PendingOrder();

  @override
  Future<RecipeDraftIngredientGroupDto> build(
    String draftId,
    String ingredientGroupId,
  ) async {
    final previous = state.value;

    final group = await ref.watch(
      _parentProvider.selectAsync(
        (groups) => groups.firstWhereOrNull((it) => it.id == ingredientGroupId),
      ),
    );

    // After deleting the group, its page is still open for a moment
    if (group == null) return previous ?? (throw StateError('Unknown group'));

    return group.copyWith(
      ingredients: _order.apply(
        group.ingredients.sortedBy((it) => it.index),
        (it) => it.id,
      ),
    );
  }

  /// Returns the id, or null if saving failed.
  Future<String?> createIngredient() async {
    final id = const Uuid().v4();
    final index = state.value!.ingredients.length;

    final form = _baseForm;

    form['ingredients'] = [
      {'id': id, 'index': index},
    ];

    final saved = await ref
        .read(_parentProvider.notifier)
        .updateChild(form, retry: false);

    return saved ? id : null;
  }

  Future<bool> delete() async {
    final form = _baseForm;

    form['delete'] = true;

    return await ref
        .read(_parentProvider.notifier)
        .updateChild(form, retry: false);
  }

  Future<bool> setLabel(String label) async {
    final form = _baseForm;

    form['label'] = label.trimToNull;

    return await ref.read(_parentProvider.notifier).updateChild(form);
  }

  /// Shows the new order immediately and saves it in the background. If that fails,
  /// the last saved order returns.
  Future<bool> reorder(int oldIndex, int newIndex) async {
    final group = state.value!;
    final ingredients = [...group.ingredients].swapItems(oldIndex, newIndex);
    state = AsyncData(group.copyWith(ingredients: ingredients));

    final form = _baseForm;

    form['ingredients'] = ingredients
        .mapIndexed((index, item) => {'id': item.id, 'index': index})
        .toList();

    final parent = ref.read(_parentProvider.notifier);

    return await _order.save(
      ingredients.map((it) => it.id).toList(),
      save: () => parent.updateChild(form, retry: false),
      undo: () {
        if (ref.mounted) ref.invalidateSelf();
      },
    );
  }

  Future<bool> updateChild(
    Map<String, dynamic> childForm, {
    bool retry = true,
  }) async {
    final form = _baseForm;

    form['ingredients'] = [childForm];

    return await ref
        .read(_parentProvider.notifier)
        .updateChild(form, retry: retry);
  }
}
