import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts_id.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_recipe_editor_item_tags.g.dart';

@riverpod
class PRecipeEditorItemTags extends _$PRecipeEditorItemTags {
  PRestRecipeDraftsIdProvider get _parentProvider =>
      pRestRecipeDraftsIdProvider(draftId);

  @override
  Future<List<String>> build(String draftId) async {
    return ref.watch(_parentProvider.selectAsync((data) => data.tags));
  }

  Future<bool> addTag(String label) async {
    if (state.value!.any((tag) => tag == label)) return true;

    final list = state.value!.toList();
    list.add(label);

    return await ref.read(_parentProvider.notifier).setForm({'tags': list});
  }

  Future<bool> deleteTag(String draft) async {
    final list = state.value!.toList();

    list.remove(draft);

    return await ref.read(_parentProvider.notifier).setForm({'tags': list});
  }
}
