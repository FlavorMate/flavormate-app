import 'package:flavormate/core/apis/rest/p_dio_private.dart';
import 'package:flavormate/core/riverpod/save_state/p_save_state.dart';
import 'package:flavormate/core/utils/u_localizations.dart';
import 'package:flavormate/data/datasources/features/recipe_draft_controller_api.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_dto.dart';
import 'package:flavormate/data/models/shared/enums/course.dart';
import 'package:flavormate/data/models/shared/enums/diet.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/data/repositories/features/books/p_rest_books.dart';
import 'package:flavormate/data/repositories/features/highlights/p_rest_highlights.dart';
import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts.dart';
import 'package:flavormate/data/repositories/features/recipes/p_rest_recipes.dart';
import 'package:flavormate/data/repositories/features/stories/p_rest_stories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_rest_recipe_drafts_id.g.dart';

@riverpod
class PRestRecipeDraftsId extends _$PRestRecipeDraftsId {
  @override
  Future<RecipeDraftFullDto> build(String id) async {
    final dio = ref.watch(pDioPrivateProvider);

    final client = RecipeDraftControllerApi(dio);

    final language = currentLanguage().name;

    final response = await client.getRecipeDraftsId(id: id, language: language);

    return response;
  }

  Future<ApiResponse<void>> delete() async {
    final dio = ref.read(pDioPrivateProvider);

    final client = RecipeDraftControllerApi(dio);

    final response = await client.deleteRecipeDraftsId(id: id);

    ref.invalidate(pRestRecipeDraftsProvider);

    return response;
  }

  Future<bool> setDiet(Diet diet) async {
    return await setForm({'diet': diet.name}, retry: false);
  }

  Future<bool> setCourse(Course course) async {
    return await setForm({'course': course.name}, retry: false);
  }

  /// Without a [fileId], the newest image becomes the cover.
  Future<bool> setCover(String? fileId) async {
    return await setForm({'cover': fileId}, retry: false);
  }

  Future<ApiResponse<void>> upload({bool force = false}) async {
    final dio = ref.read(pDioPrivateProvider);

    final client = RecipeDraftControllerApi(dio);

    final response = await client.postRecipeDraftsId(id, force: force);

    ref.invalidate(pRestRecipesProvider);

    if (!response.hasError) {
      // They show the name or the cover of the recipe
      ref.invalidate(pRestBooksProvider);
      ref.invalidate(pRestHighlightsProvider);
      ref.invalidate(pRestStoriesProvider);
    }

    return response;
  }

  /// Returns whether the change was saved. Set [retry] to false if the page doesn't
  /// show the change until it is saved.
  Future<bool> setForm(Map<String, dynamic> form, {bool retry = true}) async {
    // The provider may already be disposed when the change is saved, for example if
    // the page was closed meanwhile
    final container = ref.container;

    final dio = ref.read(pDioPrivateProvider);

    final client = RecipeDraftControllerApi(dio);

    final saved = await container
        .read(pSaveStateProvider(id).notifier)
        .run(
          form,
          (form) => client.putRecipeDraftsId(id: id, form: form),
          retry: retry,
        );

    // Keep showing the draft if the server can't be reached
    if (!saved) return false;

    container.invalidate(pRestRecipeDraftsIdProvider(id));
    container.invalidate(pRestRecipeDraftsProvider);

    return true;
  }
}
