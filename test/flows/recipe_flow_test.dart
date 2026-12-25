import 'package:flavormate/presentation/common/widgets/f_circle_avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'support/flow_app.dart';
import 'support/open_api.dart';
import 'support/simulated_server.dart';

void main() {
  setUpFlows();

  testFlow(
    'Cooking a recipe',
    looks: Look.values,
    prepare: _addCompleteRecipe,
    (app) async {
      final l10n = app.l10n;
      await app.tap('Pancakes');
      await app.step('Recipe');

      await app.finds(find.textContaining('250'));
      await app.step('Two portions');
      await app.tap(Symbols.add_rounded);
      await app.tap(Symbols.add_rounded);
      app.sees(find.textContaining('500'));
      await app.step('Four portions');

      await app.finds(l10n.f_recipe_ratings__your_rating);
      await app.step('End of the recipe');

      await app.tap(l10n.f_recipe_layout__guided_cooking);
      app.sees('Mix everything.');
      await app.step('First step');
      for (final step in const ['Wait 5 minutes.', '', 'Bake them.', '', '']) {
        await app.tap(l10n.btn_next);
        if (step.isNotEmpty) app.sees(step);
        await app.step('Next step $step');
      }
      await app.tap(l10n.btn_close);
      app.seesNot(l10n.btn_close);
      expect(app.location, startsWith('/recipes/'));
    },
  );

  testFlow(
    'Changing the font size while cooking',
    prepare: _addCompleteRecipe,
    (app) async {
      final l10n = app.l10n;
      double size() =>
          app.tester.getSize(find.text('Mix everything.').last).height;
      await app.tap('Pancakes');
      await app.tap(l10n.f_recipe_layout__guided_cooking);
      final before = size();
      await app.tap(find.byIcon(Symbols.more_vert_rounded).last);
      for (var i = 0; i < 10; i++) {
        await app.tap(
          l10n.f_recipe_guided_dialog__options__increase_font__title,
        );
      }
      await app.step('Options');
      await app.tap(find.text(l10n.btn_close).last);
      expect(size(), greaterThan(before));
      await app.step('Very large');
    },
  );

  testFlow(
    'Rating a recipe',
    prepare: (server) {
      final ben = server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
      final recipe = server.addRecipe('Pancakes');
      server.ratings[recipe['id'] as String] = {ben['id'] as String: 2};
    },
    (app) async {
      final l10n = app.l10n;
      Map<String, int> ratings() => app.server.ratings.values.single;
      await app.tap('Pancakes');
      await app.finds(l10n.f_recipe_ratings__your_rating);
      app.sees(l10n.f_recipe_ratings__rating(1));
      await app.step('Not rated yet');

      await app.tap(app.star(4));
      app.sees(l10n.f_recipe_ratings__rating(2));
      expect(ratings().values, unorderedEquals([2, 4]));
      await app.step('Rated');

      await app.tap(app.star(5));
      expect(ratings().values, unorderedEquals([2, 5]));

      await app.tap(Symbols.delete_rounded);
      expect(ratings().values, [2]);
      app.sees(l10n.f_recipe_ratings__rating(1));
    },
  );

  testFlow(
    'Rating a recipe without a connection',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      final l10n = app.l10n;
      await app.tap('Pancakes');
      await app.finds(l10n.f_recipe_ratings__your_rating);
      app.server.online = false;
      await app.tap(app.star(1));
      app.sees(l10n.common__save_on_error);
      await app.step('No connection');

      app.server.online = true;
      await app.tap(app.star(5));
      expect(app.server.ratings.values.single.values, [5]);
    },
  );

  testFlow('Sharing a recipe', prepare: _addCompleteRecipe, (app) async {
    await app.tap('Pancakes');
    await app.tap(Symbols.share_rounded);
    expect(app.shared.single, contains('Pancakes'));
    expect(app.shared.single, contains('${SimulatedServer.url}/s/'));

    app.server.online = false;
    await app.tap(Symbols.share_rounded);
    app.sees(app.l10n.recipes_item_page__share_on_error);
    app.sees('Pancakes');
    await app.step('No connection');
  });

  testFlow(
    'Opening the source of a recipe',
    prepare: _addCompleteRecipe,
    (app) async {
      final l10n = app.l10n;
      await app.tap('Pancakes');
      await app.tap(l10n.f_recipe_published__open_original);
      await app.step('Open the website?');
      expect(app.openedUrls, isEmpty);
      await app.tap(l10n.btn_yes);
      expect(app.openedUrls, ['https://example.com/pancakes']);
    },
  );

  testFlow(
    'Deleting a recipe fails the first time',
    prepare: (server) => server
      ..addRecipe('Pancakes')
      ..failNext('DELETE /v3/recipes/{id}'),
    (app) async {
      final l10n = app.l10n;
      await app.tap('Pancakes');
      await app.tap(Symbols.more_vert_rounded);
      app.seesNot(l10n.recipes_item_action_button__transfer);
      await app.step('Menu');
      await app.tap(l10n.recipes_item_action_button__delete);
      await app.tap(l10n.btn_yes);
      app.sees(l10n.recipes_item_page__delete_failure);
      await app.step('Not deleted');
      await app.wait(const Duration(seconds: 5));

      await app.tap(Symbols.more_vert_rounded);
      await app.tap(l10n.recipes_item_action_button__delete);
      await app.tap(l10n.btn_yes);
      expect(app.location, '/home');
      app.sees(l10n.recipes_item_page__delete_success);
      app.seesNot('Pancakes');
      expect(app.server.recipes, isEmpty);
      await app.step('Deleted');
    },
  );

  testFlow(
    'A recipe of somebody else',
    prepare: (server) {
      server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
      server.addRecipe('Steak', username: 'ben');
    },
    (app) async {
      await app.tap('Steak');
      app.seesNot(Symbols.more_vert_rounded);
      await app.finds('Ben Example');
      await app.step('Author');
    },
  );

  testFlow(
    'An administrator changes the owner',
    prepare: (server) {
      (server.accounts.single['roles'] as List).add('Admin');
      server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
      server.addRecipe('Pancakes');
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap('Pancakes');
      await app.tap(Symbols.more_vert_rounded);
      await app.tap(l10n.recipes_item_action_button__transfer);
      await app.step('Choose the owner');
      await app.tap('Ben Example');
      app.sees(l10n.recipes_item_page__transfer_success);
      await app.finds('Ben Example');
      await app.step('Changed');
      final owner = app.server.recipes.single['ownedBy'] as Json;
      expect(owner['username'], 'ben');
    },
  );

  testFlow(
    'The recipe was deleted in the meantime',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      app.server.recipes.clear();
      await app.tap('Pancakes');
      app.sees(app.l10n.recipes_item_page__on_error);
      await app.step('Not found');
      await app.back();
      expect(app.location, '/home');
    },
  );

  testFlow(
    'Finding ideas on the home page',
    prepare: (server) {
      server.addRecipe('Pancakes', photo: true);
      server.addRecipe('Bread', photo: true)['course'] = 'Bakery';
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.home_quick_actions__cooking);
      app.sees('Pancakes');
      app.seesNot('Bread');
      await app.step('Cooking');
      await app.tap(Symbols.refresh_rounded);
      app.sees('Pancakes');
      await app.back();

      await app.tap(l10n.home_quick_actions__baking);
      app.sees('Bread');
      await app.back();

      await app.tap(l10n.home_quick_actions__random);
      expect(app.location, startsWith('/recipes/'));
      await app.back();

      await app.tap(l10n.home_quick_actions__all_recipes);
      app
        ..sees('Pancakes')
        ..sees('Bread');
      await app.step('All recipes');
    },
  );

  testFlow('No ideas on a new server', (app) async {
    final l10n = app.l10n;
    await app.tap(l10n.home_quick_actions__random);
    app.sees(l10n.home_quick_actions__no_recipe_available);
    await app.step('No random recipe');
    await app.tap(l10n.home_quick_actions__cooking);
    app.sees(l10n.suggestion_page__on_empty);
    await app.step('Nothing to cook');
    await app.back();
    await app.tap(l10n.home_quick_actions__all_recipes);
    app.sees(l10n.recipes_page__on_empty);
    await app.step('No recipes');
  });

  testFlow(
    'The page "More" if the account could not be loaded',
    prepare: (server) => server.failNext('GET /v3/accounts/self'),
    (app) async {
      await app.tap(app.l10n.main_layout__more);
      app.sees(app.l10n.more_page__recipe_editor);
      await app.step('More');
    },
  );

  for (final request in const [
    'GET /v3/accounts/self',
    'GET /v3/accounts/{id}',
  ]) {
    testFlow(
      'The account is loaded again after an error of $request',
      prepare: (server) => server.failNext(request, times: 2),
      (app) async {
        expect(find.byType(FCircleAvatar), findsNothing);
        await app.wait(const Duration(seconds: 11));
        expect(find.byType(FCircleAvatar), findsNothing);
        await app.wait(const Duration(seconds: 11));
        await app.tap(find.byType(FCircleAvatar));
        app.sees(
          app.l10n.home_account_dialog_account_section__headline(
            'Anna Example',
          ),
        );
      },
    );
  }

  testFlow(
    'Finding ideas without a connection',
    prepare: (server) => server
      ..addRecipe('Pancakes')
      ..failNext('GET /v3/accounts/self'),
    (app) async {
      final l10n = app.l10n;
      app.server.online = false;
      await app.tap(l10n.home_quick_actions__random);
      app.sees(l10n.home_quick_actions__random_on_error);
      await app.step('No random recipe');

      await app.tap(l10n.home_quick_actions__cooking);
      app.sees(l10n.suggestion_page__on_error);
      await app.step('No suggestions');

      app.server.online = true;
      await app.tap(Symbols.refresh_rounded);
      app.sees('Pancakes');
      await app.back();

      await app.tap(l10n.home_quick_actions__random);
      expect(app.location, startsWith('/recipes/'));
    },
  );

  for (final name in const [null, 'Dough']) {
    testFlow(
      name == null ? 'One group without a name' : 'One group with a name',
      prepare: (server) {
        final recipe = server.addRecipe('Pancakes');
        for (final groups in const ['ingredientGroups', 'instructionGroups']) {
          ((recipe[groups] as List).single as Json)['label'] = name;
        }
      },
      (app) async {
        final l10n = app.l10n;
        final lists = [l10n.f_recipe_ingredients, l10n.f_recipe_instructions];
        final groups = [
          l10n.f_recipe_ingredient_group_list__title,
          l10n.f_recipe_instruction_group_list__title,
        ];

        await app.tap('Pancakes');
        for (final heading in name == null ? lists : groups) {
          await app.finds(heading);
          await app.step(heading);
        }
        for (final heading in name == null ? groups : lists) {
          expect(find.text(heading), findsNothing);
        }
      },
    );
  }

  testFlow(
    'Browsing by category and tag',
    prepare: (server) {
      final recipe = server.addRecipe('Pancakes', photo: true, tags: ['quick']);
      server.setCategories(recipe, ['Birthday']);
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.main_layout__more);
      await app.tap(l10n.more_page__categories);
      await app.step('Categories');
      await app.tap('Birthday');
      app.sees('Pancakes');
      await app.step('Birthday');
      await app.back();
      await app.tap('Winter');
      app.sees(l10n.recipes_page__on_empty);
      await app.step('Winter');
      await app.back();
      await app.back();

      await app.tap(l10n.more_page__tags);
      await app.step('Tags');
      await app.tap('quick');
      app.sees('Pancakes');
      await app.step('Tag');

      // From the recipe back to its category and tag
      await app.tap('Pancakes');
      await app.tap('Birthday');
      expect(app.location, startsWith('/categories/'));
      await app.back();
      await app.tap('#quick');
      expect(app.location, startsWith('/tags/'));
    },
  );
}

/// With everything that a recipe can have.
void _addCompleteRecipe(SimulatedServer server) {
  final recipe = server.addRecipe('Pancakes', photo: true, tags: ['quick']);
  server.setCategories(recipe, ['Birthday']);
  Json group(int index, String label, List<String> steps) => {
    'id': server.newId(),
    'index': index,
    'label': label,
    'instructions': [
      for (final (index, step) in steps.indexed)
        {'id': server.newId(), 'index': index, 'label': step},
    ],
  };
  recipe
    ..['url'] = 'https://example.com/pancakes'
    ..['prepTime'] = 'PT1H5M'
    ..['instructionGroups'] = [
      group(0, 'Dough', ['Mix everything.', 'Wait 5 minutes.']),
      group(1, 'Pan', ['Bake them.']),
    ];
}

extension on FlowApp {
  /// Only the stars of the own rating are buttons.
  Finder star(int level) => find
      .descendant(
        of: find.byWidgetPredicate((it) => it is M3EIconButton),
        matching: find.byIcon(Symbols.star_rounded),
      )
      .at(level - 1);
}
