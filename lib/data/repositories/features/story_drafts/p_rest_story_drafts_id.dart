import 'package:flavormate/core/apis/rest/p_dio_private.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/riverpod/save_state/p_save_state.dart';
import 'package:flavormate/data/datasources/features/story_draft_controller_api.dart';
import 'package:flavormate/data/models/features/story_drafts/story_draft_dto.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/data/repositories/features/stories/p_rest_stories.dart';
import 'package:flavormate/data/repositories/features/story_drafts/p_rest_story_drafts.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_rest_story_drafts_id.g.dart';

@riverpod
class PRestStoryDraftsId extends _$PRestStoryDraftsId {
  @override
  Future<StoryDraftFullDto> build({required String storyDraftId}) async {
    final dio = ref.watch(pDioPrivateProvider);

    final client = StoryDraftControllerApi(dio);

    final response = await client.getStoryDraftsId(id: storyDraftId);

    return response;
  }

  Future<ApiResponse<void>> delete() async {
    final dio = ref.read(pDioPrivateProvider);

    final client = StoryDraftControllerApi(dio);

    final response = await client.deleteStoryDraftsId(id: storyDraftId);

    ref.invalidate(pRestStoryDraftsProvider);

    return response;
  }

  Future<ApiResponse<String>> upload({bool force = false}) async {
    final dio = ref.read(pDioPrivateProvider);

    final client = StoryDraftControllerApi(dio);

    final response = await client.postStoryDraftsId(
      id: storyDraftId,
      force: force,
    );

    ref.invalidate(pRestStoriesProvider);
    ref.invalidate(pRestStoryDraftsProvider);

    return response;
  }

  Future<bool> setLabel(String label) async {
    return await setForm({'label': label.trimToNull});
  }

  Future<bool> setContent(String content) async {
    return await setForm({'content': content.trimToNull});
  }

  Future<bool> setRecipe(String? recipe) async {
    return await setForm({'recipe': recipe?.trimToNull}, retry: false);
  }

  /// Returns whether the change was saved. Set [retry] to false if the page doesn't
  /// show the change until it is saved.
  Future<bool> setForm(Map<String, dynamic> form, {bool retry = true}) async {
    // The provider may already be disposed when the change is saved, for example if
    // the page was closed meanwhile
    final container = ref.container;

    final dio = ref.read(pDioPrivateProvider);

    final client = StoryDraftControllerApi(dio);

    final saved = await container
        .read(pSaveStateProvider(storyDraftId).notifier)
        .run(
          form,
          (form) => client.putStoryDraftsId(id: storyDraftId, form: form),
          retry: retry,
        );

    // Keep showing the draft if the server can't be reached
    if (!saved) return false;

    container.invalidate(
      pRestStoryDraftsIdProvider(storyDraftId: storyDraftId),
    );
    container.invalidate(pRestStoryDraftsProvider);

    return true;
  }
}
