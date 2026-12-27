import 'package:flavormate/core/constants/route_constants.dart';
import 'package:flavormate/core/storage/secure_storage/providers/p_ss_jwt.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_auth_state.g.dart';

/// The current authentication state of the app.
///
/// This notifier is responsible for saving/removing the token and profile info
/// to the storage through the [Login] and [logout] methods.
@riverpod
class PAuthState extends _$PAuthState {
  @override
  AuthState build() {
    final jwt = ref.watch(pSSJwtProvider);

    if (jwt.value == null) return .unauthenticated;

    return .authenticated;
  }
}

/// The possible authentication states of the app.
enum AuthState {
  unknown(
    redirectPath: RouteConstants.root,
    allowedPaths: [RouteConstants.root],
  ),
  unauthenticated(
    redirectPath: RouteConstants.Auth,
    allowedPaths: [
      RouteConstants.Auth,
      RouteConstants.AuthLogin,
      RouteConstants.AuthRegister,
      RouteConstants.Server,
      RouteConstants.ServerOutdated,
      RouteConstants.AuthRecovery,
      RouteConstants.Registration,
    ],
  ),
  authenticated(
    redirectPath: RouteConstants.Splash,
    allowedPaths: [
      RouteConstants.Splash,
      RouteConstants.Home,
      RouteConstants.HomeStories,
      RouteConstants.HomeHighlights,
      RouteConstants.HomeLatest,
      // Library
      RouteConstants.Library,
      RouteConstants.LibraryItem,

      // More
      RouteConstants.More,

      // Settings
      RouteConstants.SettingsAccount,
      RouteConstants.SettingsAccountDelete,
      RouteConstants.SettingsAccountDiet,
      RouteConstants.SettingsAccountDisplayName,
      RouteConstants.SettingsAccountEmail,
      RouteConstants.SettingsAccountPassword,
      RouteConstants.SettingsAccountSessions,
      RouteConstants.SettingsAccountOidc,
      RouteConstants.SettingsApp,
      RouteConstants.SettingsAppTheme,
      RouteConstants.SettingsAppImageMode,
      RouteConstants.SettingsAppAppIconMode,

      // Misc
      RouteConstants.NoConnection,
      RouteConstants.ServerOutdated,

      // Search
      RouteConstants.Search,

      // Suggestion
      RouteConstants.Suggestion,

      // Recipes
      RouteConstants.Recipes,
      RouteConstants.RecipesItem,
      RouteConstants.RecipesItemFiles,

      // Categories
      RouteConstants.Categories,
      RouteConstants.CategoriesItem,

      // Tags
      RouteConstants.Tags,
      RouteConstants.TagsItem,

      // Accounts
      RouteConstants.Accounts,
      RouteConstants.AccountsItem,
      RouteConstants.AccountsItemBooks,
      RouteConstants.AccountsItemRecipes,
      RouteConstants.AccountsItemStories,

      // Recipe Editor
      RouteConstants.RecipeEditor,
      RouteConstants.RecipeEditorItem,
      RouteConstants.RecipeEditorItemCommon,
      RouteConstants.RecipeEditorItemServing,
      RouteConstants.RecipeEditorItemDurations,
      RouteConstants.RecipeEditorItemIngredientGroups,
      RouteConstants.RecipeEditorItemIngredientGroupsItem,
      RouteConstants.RecipeEditorItemIngredientGroupsItemIngredient,
      RouteConstants.RecipeEditorItemInstructionGroups,
      RouteConstants.RecipeEditorItemInstructionGroupsItem,
      RouteConstants.RecipeEditorItemInstructionGroupsItemInstruction,
      RouteConstants.RecipeEditorItemCourse,
      RouteConstants.RecipeEditorItemDiet,
      RouteConstants.RecipeEditorItemTags,
      RouteConstants.RecipeEditorItemCategories,
      RouteConstants.RecipeEditorItemFiles,
      RouteConstants.RecipeEditorItemOrigin,
      RouteConstants.RecipeEditorItemPreview,
      RouteConstants.RecipeEditorItemPreviewFiles,

      // Stories
      RouteConstants.StoriesItem,

      // Story Editor
      RouteConstants.StoryEditor,
      RouteConstants.StoryEditorItem,
      RouteConstants.StoryEditorItemPreview,

      // Admin pages
      RouteConstants.AdministrationAccountManagement,
      // '/admin/user',
      // '/admin/share',

      // Import - Export
      RouteConstants.RecipeImport,
      RouteConstants.RecipeImportItem,
      RouteConstants.RecipeExport,
      RouteConstants.RecipeExportItem,
    ],
  );

  const AuthState({required this.redirectPath, required this.allowedPaths});

  /// The target path to redirect when the current route is not allowed in this
  /// auth state.
  final RouteConstant redirectPath;

  /// List of paths allowed when the app is in this auth state.
  final List<RouteConstant> allowedPaths;

  bool routeIsAllowed(String? fullPath) {
    if (fullPath == null) return false;
    return allowedPaths.any((allowedPath) => allowedPath.route == fullPath);
  }
}
