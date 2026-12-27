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

  Future<bool> setTags(List<String> tags) async {
    return await ref.read(_parentProvider.notifier).setForm({
      'tags': tags,
    }, retry: false);
  }

  /// Completes when the tags are up to date again after saving them.
  Future<void> waitForReload() async {
    // This provider only notices that the draft is outdated after it was reloaded, until
    // then its own future contains the old tags
    await ref.read(_parentProvider.future);
    if (ref.mounted) await future;
  }
}
