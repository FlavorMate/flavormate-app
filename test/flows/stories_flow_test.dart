import 'package:flavormate/presentation/common/widgets/f_circle_avatar.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/open_api.dart';

void main() {
  setUpFlows();

  testFlow(
    'Writing and publishing a story',
    looks: Look.values,
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      final l10n = app.l10n;
      await app.openStoryEditor();
      app.sees(l10n.story_editor_page__on_empty);
      await app.step('No drafts');
      await app.tap(find.byType(M3EFab));
      await app.step('New draft');

      await app.tap(Symbols.arrow_forward_rounded);
      app.sees(
        l10n.story_editor_item_page__not_complete(
          [
            l10n.story_editor_item_page__recipe,
            l10n.story_editor_item_page__label,
            l10n.story_editor_item_page__content,
          ].join(', '),
        ),
      );
      await app.step('Incomplete');
      await app.wait(const Duration(seconds: 5));

      await app.chooseRecipe('Pancakes');
      await app.tap(Symbols.arrow_forward_rounded);
      app.sees(
        l10n.story_editor_item_page__not_complete(
          '${l10n.story_editor_item_page__label}, '
          '${l10n.story_editor_item_page__content}',
        ),
      );
      await app.wait(const Duration(seconds: 5));
      await app.type(l10n.story_editor_item_page__label, 'Sunday mornings');
      await app.type(
        l10n.story_editor_item_page__content,
        'Every Sunday, the whole family makes pancakes.\n\nWith syrup!',
      );
      await app.wait();
      expect(app.storyDraft, containsPair('label', 'Sunday mornings'));
      await app.step('Filled in');

      await app.tap(Symbols.arrow_forward_rounded);
      expect(app.location, endsWith('/preview'));
      await app.step('Preview');
      await app.tap(Symbols.upload_rounded);
      expect(app.location, '/home');
      app.sees(l10n.story_editor_item_preview_page__upload_success);
      await app.step('Published');
      await app.finds('Sunday mornings');

      await app.tap('Sunday mornings');
      app.sees(find.textContaining('the whole family'));
      await app.step('Story');
      expect(app.server.storyDrafts, isEmpty);
    },
  );

  testFlow(
    'Leaving a story right after typing',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      final l10n = app.l10n;
      await app.openStoryEditor();
      await app.tap(find.byType(M3EFab));
      await app.type(l10n.story_editor_item_page__label, 'Sunday');
      await app.back(wait: false);
      await app.wait();
      expect(app.storyDraft['label'], 'Sunday');
      app.sees('Sunday');
      await app.step('Drafts');

      await app.tap('Sunday');
      app.sees('Sunday');
    },
  );

  testFlow(
    'Choosing the recipe of a story again',
    prepare: (server) => server
      ..addRecipe('Pancakes', photo: true)
      ..addRecipe('Waffles'),
    (app) async {
      await app.openStoryEditor();
      await app.tap(find.byType(M3EFab));
      await app.chooseRecipe('Pancakes');
      final first = app.storyDraft['_recipe'];
      await app.tap(Symbols.delete_rounded);
      expect(app.storyDraft['_recipe'], isNull);
      await app.step('Removed');
      await app.chooseRecipe('Waffles');
      expect(app.storyDraft['_recipe'], isNot(first));
      await app.step('Other recipe');
    },
  );

  testFlow(
    'Choosing a recipe without a connection',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      final l10n = app.l10n;
      await app.openStoryEditor();
      await app.tap(find.byType(M3EFab));
      app.server.failNext('PUT /v3/story-drafts/{id}');
      await app.searchRecipe('Pancakes');
      await app.tap(find.widgetWithText(FTile, 'Pancakes'));
      await app.step('Not saved');
      app.sees(l10n.common__save_on_error);

      await app.searchRecipe('Pancakes');
      await app.tap(find.widgetWithText(FTile, 'Pancakes'));
      expect(app.storyDraft['_recipe'], isNotNull);
      app.sees('Pancakes');
      await app.step('Saved');
    },
  );

  testFlow(
    'Losing the connection while writing a story',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      final l10n = app.l10n;
      await app.openStoryEditor();
      await app.tap(find.byType(M3EFab));
      app.server.online = false;
      await app.type(l10n.story_editor_item_page__label, 'Sunday');
      await app.wait();
      app.sees('Sunday');
      await app.step('Not saved');

      app.server.online = true;
      await app.type(l10n.story_editor_item_page__content, 'Every week');
      await app.wait(const Duration(seconds: 5));
      expect(app.storyDraft, containsPair('label', 'Sunday'));
      expect(app.storyDraft, containsPair('content', 'Every week'));
    },
  );

  testFlow(
    'Publishing a story fails, then works',
    prepare: (server) => server
      ..addStory('Sunday', server.addRecipe('Pancakes'))
      ..failNext('POST /v3/story-drafts/{id}'),
    (app) async {
      final l10n = app.l10n;
      await app.editStory('Sunday');
      await app.type(l10n.story_editor_item_page__label, 'Monday');
      await app.tap(Symbols.arrow_forward_rounded);
      await app.tap(Symbols.upload_rounded);
      app.sees(l10n.story_editor_item_preview_page__upload_failure);
      await app.step('Failed');
      await app.wait(const Duration(seconds: 5));

      await app.tap(Symbols.upload_rounded);
      expect(app.location, '/home');
      app
        ..sees('Monday')
        ..seesNot('Sunday');
      expect(app.server.stories, hasLength(1));
    },
  );

  testFlow(
    'The story was changed by somebody else',
    prepare: (server) =>
        server.addStory('Sunday', server.addRecipe('Pancakes')),
    (app) async {
      final l10n = app.l10n;
      await app.editStory('Sunday');
      app.server.stories.single['_revision'] = 7;
      await app.tap(Symbols.arrow_forward_rounded);
      await app.tap(Symbols.upload_rounded);
      app.sees(l10n.f_publish_conflict_dialog__publish_anyway);
      await app.step('Conflict');
      await app.tap(l10n.f_publish_conflict_dialog__publish_anyway);
      expect(app.location, '/home');
      expect(app.server.storyDrafts, isEmpty);
    },
  );

  testFlow(
    'Deleting a story and a draft',
    prepare: (server) =>
        server.addStory('Sunday', server.addRecipe('Pancakes', photo: true)),
    (app) async {
      final l10n = app.l10n;
      await app.editStory('Sunday');
      await app.back();
      await app.tap(Symbols.more_vert_rounded);
      await app.tap(l10n.stories_item_action_button__delete);
      await app.step('Delete the story?');
      await app.tap(l10n.btn_yes);
      expect(app.location, '/home');
      app.seesNot('Sunday');
      expect(app.server.stories, isEmpty);
      await app.step('Deleted');

      await app.openStoryEditor();
      app.sees(l10n.story_editor_page__table_update);
      await app.step('Draft of the deleted story');
      await app.tap(Symbols.delete_rounded);
      await app.tap(l10n.btn_yes);
      app.sees(l10n.story_editor_page__on_empty);
      expect(app.server.storyDrafts, isEmpty);
    },
  );

  testFlow(
    'The recipe of a draft was deleted',
    prepare: (server) =>
        server.addStory('Sunday', server.addRecipe('Pancakes', photo: true)),
    (app) async {
      await app.editStory('Sunday');
      app.server.recipes.clear();
      await app.back();
      await app.back();
      await app.openStoryEditor();
      await app.tap('Sunday');
      await app.step('Without a recipe');
      app.sees(app.l10n.story_editor_item_recipe_search__search_recipes);
    },
  );

  testFlow(
    'The draft of a story cannot be loaded',
    prepare: (server) => server.failNext('GET /v3/story-drafts/{id}'),
    (app) async {
      await app.openStoryEditor();
      await app.tap(find.byType(M3EFab));
      app.sees(app.l10n.story_editor_item_page__on_error);
      await app.step('Error');
    },
  );

  testFlow(
    'Opening the recipe of a story without a photo',
    prepare: (server) =>
        server.addStory('Sunday', server.addRecipe('Pancakes')),
    (app) async {
      await app.tap('Sunday');
      await app.step('Story');
      await app.tap('Pancakes');
      expect(app.location, startsWith('/recipes/'));
    },
  );

  testFlow(
    'A story of somebody else',
    prepare: (server) {
      server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
      server.addStory(
        'Sunday',
        server.addRecipe('Pancakes', photo: true),
        username: 'ben',
      );
    },
    (app) async {
      await app.tap('Sunday');
      app.seesNot(Symbols.more_vert_rounded);
      app.sees('Ben Example');
      await app.tap('Pancakes');
      expect(app.location, startsWith('/recipes/'));
    },
  );

  testFlow(
    'The home page of a busy server',
    looks: Look.values,
    prepare: (server) {
      for (final name in const ['Pancakes', 'Waffles', 'Bread', 'Soup']) {
        final recipe = server.addRecipe(name, photo: name != 'Soup');
        server.highlights.add(recipe);
        server.addStory('How we discovered $name', recipe);
      }
    },
    (app) async {
      final l10n = app.l10n;
      await app.step('Home');

      for (final title in [
        l10n.home_stories_carousel__title,
        l10n.home_highlights_carousel__title,
        l10n.home_latest_recipe_carousel__title,
      ]) {
        await app.tapArrow(title);
        await app.step(title);
        app.sees(title);
        // Also with large text, the names have enough space
        final name = find.textContaining('Bread');
        await app.finds(name);
        expect(
          app.tester.getSize(name).height,
          greaterThanOrEqualTo((24 * app.look.textScale).floor()),
        );
        await app.back();
      }
    },
  );

  testFlow(
    'The home page of a new server',
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;
      app
        ..seesNot(l10n.home_stories_carousel__title)
        ..seesNot(l10n.home_highlights_carousel__title);
      await app.finds(l10n.home_latest_page__on_empty);
      await app.step('Nothing yet');
    },
  );

  testFlow(
    'The home page without stories',
    prepare: (server) =>
        server.highlights.add(server.addRecipe('Pancakes', photo: true)),
    (app) async {
      final l10n = app.l10n;
      app
        ..seesNot(l10n.home_stories_carousel__title)
        ..sees(l10n.home_highlights_carousel__title);
      await app.step('No stories');
    },
  );

  testFlow(
    'Tapping right next to small buttons',
    prepare: (server) => server.addBook(
      'Breakfast',
      recipes: [server.addRecipe('Pancakes', photo: true)],
    ),
    (app) async {
      final l10n = app.l10n;
      // The buttons are 40 × 40, but should react like 48 × 48
      Future<void> tapCorner(Object target) async {
        final center = app.tester.getCenter(
          target is IconData ? find.byIcon(target) : target as Finder,
        );
        await app.tester.tapAt(center + const Offset(-22, 22));
        await app.wait();
      }

      await tapCorner(find.byType(FCircleAvatar));
      app.sees(l10n.home_account_dialog_account_section__manage_account);
      await tapCorner(Symbols.close_rounded);
      app.seesNot(l10n.home_account_dialog_account_section__manage_account);

      await app.tap(l10n.main_layout__library);
      await app.tap('Breakfast');
      await tapCorner(Symbols.more_vert_rounded);
      app.sees(l10n.library_item_page__share);
      await app.tap(l10n.library_item_page__share);
      app.sees(l10n.library_item_info_header__public);

      // The button itself must not react twice
      await app.tap(Symbols.filter_alt_rounded);
      app.sees(l10n.order_direction__descending);
      await app.tap(l10n.btn_apply);
      app.seesNot(l10n.order_direction__descending);

      await tapCorner(find.byType(BackButtonIcon));
      expect(app.location, '/library');
    },
  );

  testFlow(
    'Opening the recipes of the day with large text',
    looks: const [Look.smallPhoneLargeText],
    prepare: (server) =>
        server.highlights.add(server.addRecipe('Pancakes', photo: true)),
    (app) async {
      final title = app.l10n.home_highlights_carousel__title;
      await app.tapArrow(title);
      app.sees(title);
      await app.step('Recipes of the day');
    },
  );

  testFlow(
    'The home page without a connection',
    prepare: (server) {
      for (final list in const ['stories', 'highlights', 'recipes']) {
        server.failNext('GET /v3/$list');
      }
    },
    (app) async {
      final l10n = app.l10n;
      app
        ..sees(l10n.home_stories_carousel__on_error)
        ..sees(l10n.home_highlights_carousel__on_error);
      await app.step('Errors');
    },
  );
}

extension on FlowApp {
  /// The arrow next to a title on the home page.
  Future<void> tapArrow(String title) async {
    await finds(title);
    final row = find.ancestor(of: find.text(title), matching: find.byType(Row));
    await tap(
      find.descendant(
        of: row,
        matching: find.byIcon(Symbols.arrow_forward_rounded),
      ),
    );
    expect(location, isNot('/home'));
  }

  Json get storyDraft => server.storyDrafts.single;

  Future<void> openStoryEditor() async {
    await tap(l10n.main_layout__more);
    await tap(l10n.more_page__story_editor);
  }

  Future<void> editStory(String name) async {
    await tap(name);
    await tap(Symbols.more_vert_rounded);
    await tap(l10n.stories_item_action_button__edit);
    expect(location, startsWith('/story-editor/'));
  }

  Future<void> searchRecipe(String name) async {
    await tap(l10n.story_editor_item_recipe_search__search_recipes);
    await tester.enterText(find.byType(EditableText).last, name);
    await wait();
  }

  Future<void> chooseRecipe(String name) async {
    await searchRecipe(name);
    await step('Search for $name');
    await tap(find.widgetWithText(FTile, name));
    await wait();
    expect(storyDraft['_recipe'], isNotNull);
    sees(field(l10n.story_editor_item_page__label));
  }
}
