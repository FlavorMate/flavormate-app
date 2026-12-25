import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/dialogs/f_loading_dialog.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'support/flow_app.dart';
import 'support/open_api.dart';
import 'support/recipe_steps.dart';
import 'support/simulated_server.dart';

const _save = 'PUT /v3/recipe-drafts/{id}';

void main() {
  setUpFlows();

  testFlow(
    'Editing a published recipe',
    looks: [Look.phone, Look.tablet],
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await _editRecipe(app);
      await app.step('Editor');

      await app.enterCommon('Waffles');
      await app.openPreview();
      app.sees('Waffles');
      await app.publish();
      app.sees(app.l10n.recipe_editor_item_preview_page__upload_success);

      expect(app.server.recipes.single['label'], 'Waffles');
      expect(app.server.recipes.single['description'], 'A recipe for testing');

      await app.tap(app.l10n.home_quick_actions__all_recipes);
      app.sees('Waffles');
      app.seesNot('Pancakes');
      await app.tap('Waffles');
      app.sees('Waffles');
      await app.step('Recipe');
    },
  );

  testFlow(
    'Edited recipes are up to date everywhere',
    prepare: (server) {
      final recipe = server.addRecipe('Pancakes');
      server
        ..highlights.add(recipe)
        ..addBook('Breakfast', recipes: [recipe]);
    },
    (app) async {
      // Loads the books, which stay open in their tab
      await app.tap(app.l10n.main_layout__library);
      app.sees('Breakfast');
      final booksLoaded = app.server.sent('GET /v3/books').length;

      await app.tap(app.l10n.main_layout__home);
      await app.tap('Pancakes');
      await app.tap(Symbols.more_vert_rounded);
      await app.tap(app.l10n.recipes_item_action_button__edit);
      await app.enterCommon('Waffles', 'Crispy');
      await app.inPage(
        app.l10n.recipe_editor_item_page__media,
        () => app.addPhoto(),
      );
      await app.openPreview();
      await app.publish();

      // The recipe of the day and the latest recipes
      expect(app.location, '/home');
      app.sees('Waffles');
      app.seesNot('Pancakes');
      await app.step('Home page');

      // The new photo is the cover of the book
      await app.tap(app.l10n.main_layout__library);
      expect(
        app.server.sent('GET /v3/books').length,
        greaterThan(booksLoaded),
      );
      await app.step('Library');

      await app.tap(app.l10n.main_layout__home);
      await app.tap('Waffles');
      app.sees('Crispy');
    },
  );

  testFlow(
    'Only one part of a recipe is missing',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await _editRecipe(app);
      app.draft['course'] = null;
      await app.enterCommon('Waffles');
      await app.openPreview();
      app.sees(
        app.l10n.recipe_editor_item_page__not_complete(
          app.l10n.recipe_editor_item_page__course,
        ),
      );
      await app.step('Course is missing');

      await app.inPage(
        app.l10n.recipe_editor_item_page__course,
        () => app.tap(app.l10n.course__dessert),
      );
      await app.openPreview();
      expect(app.location, endsWith('/preview'));
    },
  );

  testFlow(
    'Clearing a field and writing a description with several lines',
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;
      const description = 'First line\nSecond line\nThird line\nFourth line';
      await app.createDraft();
      await app.inPage(l10n.recipe_editor_item_page__common, () async {
        await app.step('Empty fields');
        final name = l10n.recipe_editor_item_common_page__name;
        await app.type(name, 'Soup');
        await app.wait();
        await app.step('Button for clearing');
        await app.tap(Symbols.close_rounded);
        await app.wait();
        expect(app.draft['label'], anyOf(isNull, isEmpty));
        // Something else can be typed right away
        final input = find.descendant(
          of: app.field(name),
          matching: find.byType(EditableText),
        );
        expect(
          app.tester.widget<EditableText>(input).focusNode.hasFocus,
          isTrue,
        );
        await app.type(name, 'Stew');
        await app.type(
          l10n.recipe_editor_item_common_page__hint__description,
          description,
        );
        await app.wait();
        await app.step('Several lines');
      });
      expect(app.draft['label'], 'Stew');
      expect(app.draft['description'], description);
    },
  );

  testFlow('Leaving right after typing', (app) async {
    await app.createDraft();
    await app.inPage(
      app.l10n.recipe_editor_item_page__common,
      () => app.type(app.l10n.recipe_editor_item_common_page__name, 'Soup'),
    );
    await app.wait();
    expect(app.draft['label'], 'Soup');
    app.sees('Soup');

    await app.back();
    app.sees('Soup');
    await app.step('Drafts');
  });

  testFlow('Continuing a draft after a restart', (app) async {
    await app.createDraft();
    await app.enterCommon('Soup');
    await app.open();
    await app.openEditor();
    await app.tap('Soup');
    await app.tap(app.l10n.recipe_editor_item_page__common);
    app.sees('Soup');
  });

  testFlow('Saving fails and is repeated', (app) async {
    await app.createDraft();
    await app.tap(app.l10n.recipe_editor_item_page__common);

    app.server.failNext(_save);
    await _typeAndSee(
      app,
      app.l10n.recipe_editor_item_common_page__name,
      'Soup',
      app.l10n.common__save_on_error,
    );
    await app.back();
    app.sees(Symbols.sync_problem_rounded);
    await app.step('Not saved');

    await app.enterCommon('Soup of the day');
    app.sees(Symbols.save_rounded);
    expect(app.draft['label'], 'Soup of the day');
  });

  testFlow(
    'Saving one field fails and another one succeeds',
    (app) async {
      await app.createDraft();
      await app.tap(app.l10n.recipe_editor_item_page__serving);
      app.server.failNext(_save);
      await app.type(app.l10n.recipe_editor_item_serving_page__amount, '4');
      await app.wait();
      await app.type(app.l10n.recipe_editor_item_serving_page__label, 'cups');
      await app.wait();
      await app.back();

      expect((app.draft['serving'] as Json)['amount'], 4);
      app.sees(Symbols.save_rounded);
    },
  );

  testFlow('A rejected value is corrected', (app) async {
    await app.createDraft();
    await app.tap(app.l10n.recipe_editor_item_page__serving);
    // The server never accepts the first value
    app.server.failNext(
      _save,
      answer: SimulatedServer.error(400, 'INVALID_REQUEST'),
    );
    await app.type(app.l10n.recipe_editor_item_serving_page__amount, '4');
    await app.wait();
    await app.type(app.l10n.recipe_editor_item_serving_page__amount, '6');
    await app.wait();
    await app.back();

    app.sees(Symbols.save_rounded);
    expect(
      app.server.sent(_save).map((it) => it.json['serving']),
      [
        {'amount': 4.0},
        {'amount': 6.0},
      ],
    );
  });

  testFlow('Adding an ingredient fails and is repeated', (app) async {
    await app.createDraft();
    await app.tap(app.l10n.recipe_editor_item_page__ingredient_groups);
    app.sees(app.l10n.recipe_editor_item_ingredient_groups_page__on_empty);

    app.server.failNext(_save);
    await app.tap(Symbols.add_rounded);
    expect(app.draft['ingredientGroups'], isEmpty);
    await app.tap(Symbols.add_rounded);
    expect(app.draft['ingredientGroups'], hasLength(1));
  });

  testFlow('An unsaved ingredient is deleted', (app) async {
    await app.createDraft();
    await _createIngredient(app);
    app.server.failNext(_save);
    await app.type(_ingredientLabel(app), 'Flour');
    await app.wait();
    await app.tap(_deleteInAppBar);
    await app.tap(app.l10n.btn_yes);
    await app.type(
      app.l10n.recipe_editor_item_ingredient_groups_item_page__label,
      'Dough',
    );
    await app.wait();

    final group = app.draft['ingredientGroups'].single as Json;
    expect(group['label'], 'Dough');
    expect(group['ingredients'], isEmpty);
  });

  testFlow('Loading the ingredient groups fails', (app) async {
    await app.createDraft();
    await app.tap(app.l10n.recipe_editor_item_page__ingredient_groups);

    // The group is created, but the draft can't be loaded again
    app.server.failNext('GET /v3/recipe-drafts/{id}');
    await app.tap(Symbols.add_rounded);
    app.sees(app.l10n.recipe_editor_item_page__on_error);
    await app.step('New group');
    await app.back();
    app.sees(app.l10n.recipe_editor_item_ingredient_groups_page__on_error);
    await app.step('Error');
  });

  testFlow(
    'Leaving the durations while they are saved',
    (app) async {
      await app.createDraft();
      await app.tap(app.l10n.recipe_editor_item_page__durations);
      await app.tap(app.l10n.recipe_editor_item_durations_page__cook_time);
      await app.type(app.l10n.time__minutes_long, '25');
      app.server.latency = const Duration(seconds: 1);
      await app.tap(app.l10n.btn_save, wait: false);
      await app.tester.pump(const Duration(milliseconds: 400));
      await app.back();
      await app.wait();
      app.checkErrors();
    },
  );

  testFlow(
    'Adding two tags quickly',
    (app) async {
      await app.createDraft();
      await app.tap(app.l10n.recipe_editor_item_page__tags);
      app.server.latency = const Duration(milliseconds: 500);
      for (final tag in ['sweet', 'quick']) {
        await app.type(app.l10n.recipe_editor_item_tags__add_tag, tag);
        await app.tester.testTextInput.receiveAction(TextInputAction.done);
        await app.tester.pump(const Duration(milliseconds: 300));
      }
      await app.wait();
      expect(app.draft['tags'], ['sweet', 'quick']);
      app.sees('#sweet');
      app.sees('#quick');

      app.server.failNext(_save);
      await app.type(app.l10n.recipe_editor_item_tags__add_tag, 'easy');
      await app.tester.testTextInput.receiveAction(TextInputAction.done);
      await app.wait();
      app.sees('#quick');
      app.seesNot('#easy');
    },
  );

  testFlow(
    'The tags stay visible while another one is saved',
    (app) async {
      await app.createDraft();
      await app.tap(app.l10n.recipe_editor_item_page__tags);
      await app.type(app.l10n.recipe_editor_item_tags__add_tag, 'sweet');
      await app.tester.testTextInput.receiveAction(TextInputAction.done);
      await app.wait();
      app.sees('#sweet');

      await app.type(app.l10n.recipe_editor_item_tags__add_tag, 'quick');
      await app.tester.testTextInput.receiveAction(TextInputAction.done);
      for (var frame = 0; frame < 60; frame++) {
        await app.tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 2)),
        );
        await app.tester.pump(const Duration(milliseconds: 16));
        app.sees('#sweet');
        app.sees('#quick');
      }
      await app.wait();
      expect(app.draft['tags'], ['sweet', 'quick']);
    },
  );

  testFlow(
    'Adding several tags without tapping the field again',
    (app) async {
      await app.createDraft();
      await app.tap(app.l10n.recipe_editor_item_page__tags);
      await app.tap(app.field(app.l10n.recipe_editor_item_tags__add_tag));
      for (final tag in ['sweet', 'quick']) {
        // Only works while the field has the focus
        app.tester.testTextInput.enterText(tag);
        await app.tester.testTextInput.receiveAction(TextInputAction.done);
        await app.wait();
        app.sees('#$tag');
        expect(app.tester.testTextInput.isVisible, isTrue);
        expect(
          app.tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue,
        );
      }
      expect(app.draft['tags'], ['sweet', 'quick']);
    },
  );

  testFlow(
    'Typing a unit without choosing the suggestion',
    (app) async {
      await app.createDraft();
      await _createIngredient(app);
      await app.type(_unitLabel(app), 'gram');
      // Closes the suggestions
      await app.tap(app.field(_amountLabel(app)));
      await app.type(_ingredientLabel(app), 'Flour');
      await app.wait();
      app.sees('gram');
      expect((_ingredient(app)['unit'] as Json)['labelSg'], 'gram');

      // Abbreviations are enough, and unknown units aren't kept
      await app.type(_unitLabel(app), 'ml');
      await app.tap(app.field(_amountLabel(app)));
      app.sees('milliliter');
      await app.type(_unitLabel(app), 'handful');
      await app.tap(app.field(_amountLabel(app)));
      app.sees('milliliter');

      await app.type(_unitLabel(app), 'piece');
      await app.back();
      await app.wait();
      expect((_ingredient(app)['unit'] as Json)['labelSg'], 'piece');

      await app.tap(find.textContaining('Flour'));
      await app.type(_unitLabel(app), '');
      await app.back();
      await app.wait();
      expect(_ingredient(app)['unit'], isNull);
    },
  );

  testFlow(
    'Amounts with a decimal comma',
    looks: [Look.phoneGermanDark],
    (app) async {
      await app.createDraft();
      await _createIngredient(app);
      await app.type(_amountLabel(app), '2,5');
      await app.wait();
      expect(_ingredient(app)['amount'], 2.5);
      await app.step('Amount');
    },
  );

  testFlow(
    'Deleting an ingredient',
    (app) async {
      await app.createDraft();
      await _createIngredient(app);
      await app.type(_ingredientLabel(app), 'Flour');
      await app.tap(_deleteInAppBar);
      await app.step('Delete?');
      await app.tap(app.l10n.btn_yes);
      expect(app.draft['ingredientGroups'].single['ingredients'], isEmpty);
      app.seesNot('Flour');

      await app.tap(_deleteInAppBar);
      app.sees(app.l10n.recipe_editor_item_ingredient_groups_item_page__delete);
      await app.step('Delete the group?');
      await app.tap(app.l10n.btn_yes);
      expect(app.draft['ingredientGroups'], isEmpty);
    },
  );

  testFlow(
    'Somebody else changed the recipe meanwhile',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await _editRecipe(app);
      await app.enterCommon('Waffles');
      app.server.changeRecipe({'label': 'Crêpes'});

      await app.openPreview();
      await app.publish();
      app.sees(app.l10n.f_publish_conflict_dialog__title);
      await app.step('Conflict');

      await app.tap(app.l10n.btn_cancel);
      expect(app.location, endsWith('/preview'));
      expect(app.server.recipes.single['label'], 'Crêpes');

      await app.publish();
      await app.tap(app.l10n.f_publish_conflict_dialog__publish_anyway);
      expect(app.location, '/home');
      expect(app.server.recipes.single['label'], 'Waffles');
    },
  );

  testFlow(
    'Discarding a draft after somebody else changed the recipe',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await _editRecipe(app);
      app.server.changeRecipe({'label': 'Crêpes'});
      await app.openPreview();
      await app.publish();
      await app.tap(app.l10n.f_publish_conflict_dialog__delete_draft);
      expect(app.server.drafts, isEmpty);
      expect(app.location, '/home');
      app.sees(app.l10n.recipe_editor_page__delete_success);

      await app.openEditor();
      app.sees(app.l10n.recipe_editor_page__on_empty);
    },
  );

  testFlow(
    'Publishing fails',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await _editRecipe(app);
      await app.openPreview();

      for (final answer in [null, SimulatedServer.error(500, 'INTERNAL')]) {
        app.server.failNext(
          'POST /v3/recipe-drafts/{id}',
          answer: answer,
        );
        await app.publish();
        app.sees(app.l10n.recipe_editor_item_preview_page__upload_failure);
        app.sees('Pancakes');
      }
      await app.step('Failed');

      await app.publish();
      expect(app.location, '/home');
    },
  );

  testFlow(
    'Going back while a recipe is published',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await _editRecipe(app);
      await app.openPreview();
      final location = app.location;

      app.server
        ..saveLatency = const Duration(seconds: 1)
        ..failNext('POST /v3/recipe-drafts/{id}');
      await app.tap(Symbols.upload_rounded, wait: false);
      await app.tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(FLoadingDialog), findsOneWidget);
      await app.picture('Publishing');

      // Only the dialog was closed, and later the page underneath
      await app.tester.binding.handlePopRoute();
      await app.tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FLoadingDialog), findsOneWidget);

      await app.wait();
      app.sees(app.l10n.recipe_editor_item_preview_page__upload_failure);
      expect(app.location, location);
    },
  );

  testFlow('Creating a draft without a connection', (app) async {
    await app.openEditor();
    app.server.online = false;
    await app.tap(Symbols.add_rounded);
    app.sees(app.l10n.recipe_editor_page__create_error);
    await app.step('No connection');
  });

  testFlow('Deleting a draft', (app) async {
    await app.createDraft();
    await app.enterCommon('Soup');
    await app.back();
    await app.tap(Symbols.delete_rounded);
    expect(find.byType(FConfirmDialog), findsOneWidget);
    await app.tap(app.l10n.btn_yes);
    app.sees(app.l10n.recipe_editor_page__on_empty);
    expect(app.server.drafts, isEmpty);
  });

  testFlow(
    'Deleting a recipe',
    prepare: (server) {
      final recipe = server.addRecipe('Pancakes');
      server
        ..addRecipe('Waffles')
        ..addBook('Breakfast', recipes: [recipe]);
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.main_layout__library);
      app.sees(_bookSubtitle(app, 1));
      await app.tap(l10n.main_layout__home);

      await _openRecipe(app, 'Pancakes');
      await app.tap(Symbols.more_vert_rounded);
      await app.step('Menu');
      await app.tap(app.l10n.recipes_item_action_button__delete);
      await app.tap(app.l10n.btn_yes);
      app.sees(app.l10n.recipes_item_page__delete_success);
      expect(app.server.recipes.single['label'], 'Waffles');
      app.seesNot('Pancakes');
      await app.step('Deleted');

      if (app.location != '/home') await app.back();
      await app.tap(l10n.main_layout__library);
      app.sees(_bookSubtitle(app, 0));
    },
  );
}

/// Text fields have the same icon to clear them.
final _deleteInAppBar = find.descendant(
  of: find.byType(FAppBar),
  matching: find.byIcon(Symbols.delete_rounded),
);

String _bookSubtitle(FlowApp app, int recipes) =>
    '${app.l10n.library_page__book_private}   -   '
    '${app.l10n.tags_page__recipe_counter(recipes)}';

Future<void> _openRecipe(FlowApp app, String label) async {
  await app.tap(app.l10n.home_quick_actions__all_recipes);
  await app.tap(label);
}

Future<void> _editRecipe(FlowApp app) async {
  await _openRecipe(app, 'Pancakes');
  await app.tap(Symbols.more_vert_rounded);
  await app.tap(app.l10n.recipes_item_action_button__edit);
  app.sees(app.l10n.recipe_editor_item_page__common);
}

/// Messages disappear after a few seconds, so this doesn't wait too long.
Future<void> _typeAndSee(
  FlowApp app,
  String label,
  String text,
  String message,
) async {
  await app.type(label, text);
  await app.tester.pump(const Duration(milliseconds: 1100));
  await app.tester.pump(const Duration(milliseconds: 500));
  await app.tester.pump(const Duration(milliseconds: 500));
  app.sees(message);
}

Future<void> _createIngredient(FlowApp app) async {
  await app.tap(app.l10n.recipe_editor_item_page__ingredient_groups);
  await app.tap(Symbols.add_rounded);
  await app.tap(
    app.l10n.recipe_editor_item_ingredient_groups_item_page__add_ingredient,
  );
}

Json _ingredient(FlowApp app) =>
    app.draft['ingredientGroups'].single['ingredients'].single as Json;

String _amountLabel(FlowApp app) =>
    app.l10n.recipe_editor_item_ingredient_groups_item_ingredient_page__amount;

String _unitLabel(FlowApp app) => app
    .l10n
    .recipe_editor_item_ingredient_groups_item_ingredient_page_unit_picker__title;

/// The page has the same title as this field.
String _ingredientLabel(FlowApp app) =>
    app.l10n.recipe_editor_item_ingredient_groups_item_ingredient_page__label;
