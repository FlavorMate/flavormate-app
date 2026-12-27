import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/route_constants.dart';
import 'package:flavormate/data/models/features/search/search_dto.dart';
import 'package:flavormate/data/models/shared/enums/course.dart';
import 'package:flavormate/generated/l10n/l10n.dart';
import 'package:flavormate/presentation/common/dialogs/f_loading_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_fullscreen_image.dart';
import 'package:flavormate/presentation/common/widgets/f_photo_hero.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

extension EBuildContext on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  Routes get routes => Routes(this);

  // Snackbar
  static const double _snackBarWidth = 600;

  /// Null on phones, where messages are as wide as the screen.
  double? get snackBarWidth =>
      MediaQuery.sizeOf(this).width > _snackBarWidth + 2 * PADDING
      ? _snackBarWidth
      : null;

  /// Replaces the current message, as it may be outdated.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showTextSnackBar(
    String text, {
    Color? backgroundColor,
    Color? foregroundColor,
    Duration duration = const .new(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(this)..clearSnackBars();

    return messenger.showSnackBar(
      SnackBar(
        width: snackBarWidth,
        // Otherwise the shadow is cut off at the sides
        clipBehavior: .none,
        backgroundColor: backgroundColor,
        duration: duration,
        content: Text(text, style: TextStyle(color: foregroundColor)),
      ),
    );
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showErrorSnackBar(
    String text,
  ) => showTextSnackBar(
    text,
    backgroundColor: colorScheme.errorContainer,
    foregroundColor: colorScheme.onErrorContainer,
  );

  Future<void> showFullscreenImage({
    required List<String> urls,
    required int index,
  }) {
    return Navigator.of(this, rootNavigator: true).push(
      FFullscreenImageRoute(
        urls: urls,
        index: index,
        preview: FPhotoHero.findPreview(this, urls[index]),
        tags: [for (final url in urls) FPhotoHero.getTag(this, url)],
        barrierLabel: MaterialLocalizations.of(
          this,
        ).modalBarrierDismissLabel,
      ),
    );
  }

  void showLoadingDialog({bool hint = false, VoidCallback? onCancel}) {
    showDialog(
      barrierDismissible: false,
      context: this,
      builder: (_) => FLoadingDialog(hint: hint, onCancel: onCancel),
    );
  }

  L10n get l10n => L10n.of(this);
}

class Routes {
  final BuildContext context;

  const Routes(this.context);

  Future categoriesItem(String id) {
    return context.pushNamed(
      RouteConstants.CategoriesItem.name,
      pathParameters: {'id': id},
    );
  }

  Future<void> recipesItem(String id, {bool replace = false}) async {
    if (replace) {
      context.pushReplacementNamed(
        RouteConstants.RecipesItem.name,
        pathParameters: {'id': id},
      );
    } else {
      await context.pushNamed(
        RouteConstants.RecipesItem.name,
        pathParameters: {'id': id},
      );
    }
  }

  Future recipesItemFiles(String id) {
    return context.pushNamed(
      RouteConstants.RecipesItemFiles.name,
      pathParameters: {'id': id},
    );
  }

  Future tagsItem(String id) {
    return context.pushNamed(
      RouteConstants.TagsItem.name,
      pathParameters: {'id': id},
    );
  }

  Future libraryItem(String id) {
    return context.pushNamed(
      RouteConstants.LibraryItem.name,
      pathParameters: {'id': id},
    );
  }

  Future storiesItem(String id) {
    return context.pushNamed(
      RouteConstants.StoriesItem.name,
      pathParameters: {'id': id},
    );
  }

  Future recipes() {
    return context.pushNamed(RouteConstants.Recipes.name);
  }

  Future accountsItem(String id) {
    return context.pushNamed(
      RouteConstants.AccountsItem.name,
      pathParameters: {'id': id},
    );
  }

  Future server({bool replace = false}) async {
    if (replace) {
      context.pushReplacementNamed(RouteConstants.Server.name);
      return;
    } else {
      return context.pushNamed(RouteConstants.Server.name);
    }
  }

  Future auth({bool replace = false}) async {
    if (replace) {
      context.pushReplacementNamed(RouteConstants.Auth.name);
      return;
    } else {
      return context.pushNamed(RouteConstants.Auth.name);
    }
  }

  Future login({bool replace = false}) async {
    if (replace) {
      context.pushReplacementNamed(RouteConstants.AuthLogin.name);
      return;
    } else {
      return context.pushNamed(RouteConstants.AuthLogin.name);
    }
  }

  Future recovery() {
    return context.pushNamed(RouteConstants.AuthRecovery.name);
  }

  Future registration() {
    return context.pushNamed(RouteConstants.AuthRegister.name);
  }

  Future storyEditorItem(String id) {
    return context.pushNamed(
      RouteConstants.StoryEditorItem.name,
      pathParameters: {'id': id},
    );
  }

  Future home({bool replace = false}) async {
    if (replace) {
      return context.goNamed(RouteConstants.Home.name);
    } else {
      return context.pushNamed(RouteConstants.Home.name);
    }
  }

  Future accountsItemStories(String id) {
    return context.pushNamed(
      RouteConstants.AccountsItemStories.name,
      pathParameters: {'id': id},
    );
  }

  Future accountsItemBooks(String id) {
    return context.pushNamed(
      RouteConstants.AccountsItemBooks.name,
      pathParameters: {'id': id},
    );
  }

  Future accountsItemRecipes(String id) {
    return context.pushNamed(
      RouteConstants.AccountsItemRecipes.name,
      pathParameters: {'id': id},
    );
  }

  Future homeStories() {
    return context.pushNamed(RouteConstants.HomeStories.name);
  }

  Future homeHighlights() {
    return context.pushNamed(RouteConstants.HomeHighlights.name);
  }

  Future homeLatest() {
    return context.pushNamed(RouteConstants.HomeLatest.name);
  }

  Future recipeEditorItem(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItem.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemCommon(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemCommon.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemServing(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemServing.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemDurations(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemDurations.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemIngredientGroups(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemIngredientGroups.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemIngredientGroupsItem(
    String draftId,
    String ingredientGroupId,
  ) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemIngredientGroupsItem.name,
      pathParameters: {
        'draftId': draftId,
        'ingredientGroupId': ingredientGroupId,
      },
    );
  }

  Future recipeEditorItemIngredientGroupsItemIngredient(
    String draftId,
    String ingredientGroupId,
    String ingredientId,
  ) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemIngredientGroupsItemIngredient.name,
      pathParameters: {
        'draftId': draftId,
        'ingredientGroupId': ingredientGroupId,
        'ingredientId': ingredientId,
      },
    );
  }

  Future recipeEditorItemInstructionGroups(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemInstructionGroups.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemInstructionGroupsItem(
    String draftId,
    String instructionGroupId,
  ) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemInstructionGroupsItem.name,
      pathParameters: {
        'draftId': draftId,
        'instructionGroupId': instructionGroupId,
      },
    );
  }

  Future recipeEditorItemInstructionGroupsItemInstruction(
    String draftId,
    String instructionGroupId,
    String instructionId,
  ) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemInstructionGroupsItemInstruction.name,
      pathParameters: {
        'draftId': draftId,
        'instructionGroupId': instructionGroupId,
        'instructionId': instructionId,
      },
    );
  }

  Future recipeEditorItemCourse(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemCourse.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemDiet(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemDiet.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemTags(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemTags.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemCategories(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemCategories.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemFiles(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemFiles.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemOrigin(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemOrigin.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemPreview(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemPreview.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future recipeEditorItemPreviewFiles(String draftId) {
    return context.pushNamed(
      RouteConstants.RecipeEditorItemPreviewFiles.name,
      pathParameters: {'draftId': draftId},
    );
  }

  Future serverOutdated() async {
    return context.replaceNamed(RouteConstants.ServerOutdated.name);
  }

  Future categories() {
    return context.pushNamed(RouteConstants.Categories.name);
  }

  Future tags() {
    return context.pushNamed(RouteConstants.Tags.name);
  }

  Future recipeEditor() {
    return context.pushNamed(RouteConstants.RecipeEditor.name);
  }

  Future storyEditor() {
    return context.pushNamed(RouteConstants.StoryEditor.name);
  }

  Future splash({required bool replace}) async {
    if (replace) {
      return context.goNamed(RouteConstants.Splash.name);
    } else {
      return context.pushNamed(RouteConstants.Splash.name);
    }
  }

  Future settingsAccount() {
    return context.pushNamed(RouteConstants.SettingsAccount.name);
  }

  Future settingsAccountDelete() {
    return context.pushNamed(RouteConstants.SettingsAccountDelete.name);
  }

  Future settingsAccountDiet() {
    return context.pushNamed(RouteConstants.SettingsAccountDiet.name);
  }

  Future settingsAccountDisplayName() {
    return context.pushNamed(RouteConstants.SettingsAccountDisplayName.name);
  }

  Future settingsAccountEmail() {
    return context.pushNamed(RouteConstants.SettingsAccountEmail.name);
  }

  Future settingsAccountPassword() {
    return context.pushNamed(RouteConstants.SettingsAccountPassword.name);
  }

  Future settingsAccountSessions() {
    return context.pushNamed(RouteConstants.SettingsAccountSessions.name);
  }

  Future settingsAccountOidc() {
    return context.pushNamed(RouteConstants.SettingsAccountOidc.name);
  }

  Future settingsApp() {
    return context.pushNamed(RouteConstants.SettingsApp.name);
  }

  Future settingsAppTheme() {
    return context.pushNamed(RouteConstants.SettingsAppTheme.name);
  }

  Future settingsAppImageMode() {
    return context.pushNamed(RouteConstants.SettingsAppImageMode.name);
  }

  Future settingsAppAppIcon() {
    return context.pushNamed(RouteConstants.SettingsAppAppIconMode.name);
  }

  Future search() {
    return context.pushNamed(RouteConstants.Search.name);
  }

  Future searchResult(SearchDto item) => switch (item.source) {
    .Account => accountsItem(item.id),
    .Book => libraryItem(item.id),
    .Category => categoriesItem(item.id),
    .Recipe => recipesItem(item.id),
    .Story => storiesItem(item.id),
    .Tag => tagsItem(item.id),
  };

  Future storyEditorItemPreview(String id) async {
    return context.pushNamed(
      RouteConstants.StoryEditorItemPreview.name,
      pathParameters: {'id': id},
    );
  }

  Future administrationAccountManagement() {
    return context.pushNamed(
      RouteConstants.AdministrationAccountManagement.name,
    );
  }

  Future suggestion(Course? course) async {
    final params = <String, String>{};

    if (course != null) {
      params['course'] = course.name;
    }

    return context.pushNamed(
      RouteConstants.Suggestion.name,
      pathParameters: params,
    );
  }

  Future recipeImport() {
    return context.pushNamed(RouteConstants.RecipeImport.name);
  }

  Future recipeImportItem(String id) {
    return context.pushNamed(
      RouteConstants.RecipeImportItem.name,
      pathParameters: {'id': id},
    );
  }

  Future recipeExport() {
    return context.pushNamed(RouteConstants.RecipeExport.name);
  }

  Future recipeExportItem(String id) {
    return context.pushNamed(
      RouteConstants.RecipeExportItem.name,
      pathParameters: {'id': id},
    );
  }
}
