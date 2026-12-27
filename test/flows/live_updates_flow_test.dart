import 'package:flavormate/data/models/features/websockets/socket_common_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';

import 'support/flow_app.dart';

const _recipes = 'GET /v3/recipes';
const _stories = 'GET /v3/stories';
const _highlights = 'GET /v3/highlights';
const _ratings = 'GET /v3/ratings/{recipeId}';

void main() {
  setUpFlows();

  testFlow(
    'Live updates only load what has changed',
    prepare: (server) {
      final recipe = server.addRecipe('Pancakes');
      server
        ..highlights.add(recipe)
        ..addStory('Sunday', recipe);
    },
    (app) async {
      // Stories and the recipe of the day show recipes, too
      await _expectLoaded(app, .NewRecipes, {_recipes, _stories, _highlights});
      await _expectLoaded(app, .NewStories, {_stories});
      await _expectLoaded(app, .NewHighlights, {_highlights});
      // The same message again
      await _expectLoaded(app, .NewHighlights, {_highlights});
      await _expectLoaded(app, .NewRatings, {});
      await _expectLoaded(app, .Reconnected, {_recipes, _stories, _highlights});
    },
  );

  testFlow(
    'Somebody else rates an open recipe',
    prepare: (server) {
      server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
      server.addRecipe('Pancakes');
    },
    (app) async {
      final l10n = app.l10n;
      final recipeId = app.server.recipes.single['id'] as String;
      final ben = app.server.accounts.last['id'] as String;
      await app.tap('Pancakes');
      await app.finds(l10n.f_recipe_ratings__your_rating);
      expect(app.server.sent(_ratings), hasLength(1));

      app.server.ratings[recipeId] = {ben: 5};
      await app.sendLiveUpdate(.NewRatings);
      await app.finds(l10n.f_recipe_ratings__rating(1));
      expect(app.server.sent(_ratings), hasLength(2));

      // The current ratings stay visible while the new ones are loaded
      app.server.ratings[recipeId] = {ben: 4, 'somebody': 5};
      await app.sendLiveUpdate(.NewRatings, wait: false);
      var loadingSteps = 0;
      for (var i = 0; i < 30; i++) {
        if (app.server.pending > 0) loadingSteps++;
        expect(find.text(l10n.f_recipe_ratings__your_rating), findsOneWidget);
        expect(find.byType(M3ELoadingIndicator), findsNothing);
        await app.tester.pump(const Duration(milliseconds: 10));
      }
      expect(loadingSteps, greaterThan(0));
      await app.finds(l10n.f_recipe_ratings__rating(2));

      // Messages may have been missed
      await app.sendLiveUpdate(.Reconnected);
      expect(app.server.sent(_ratings), hasLength(4));
    },
  );

  testFlow(
    'Somebody else renames a recipe',
    prepare: (server) => server.highlights.add(server.addRecipe('Pancakes')),
    (app) async {
      app.sees('Pancakes');
      app.server.changeRecipe({'label': 'Waffles'});
      await app.sendLiveUpdate(.NewRecipes);
      app.sees('Waffles');
      app.seesNot('Pancakes');
    },
  );

  testFlow(
    'The carousels stay visible during a live update',
    prepare: (server) {
      final recipe = server.addRecipe('Pancakes');
      server
        ..highlights.add(recipe)
        ..addStory('Sunday', recipe);
    },
    (app) async {
      final carousels = find.byType(M3ECarouselView, skipOffstage: false);
      final count = carousels.evaluate().length;
      expect(count, greaterThan(0));

      await app.sendLiveUpdate(.Reconnected, wait: false);

      var loadingSteps = 0;
      for (var i = 0; i < 30; i++) {
        if (app.server.pending > 0) loadingSteps++;
        expect(carousels, findsNWidgets(count));
        expect(find.byType(M3ELoadingIndicator), findsNothing);
        await app.tester.pump(const Duration(milliseconds: 10));
      }
      expect(loadingSteps, greaterThan(0));
    },
  );

  testFlow('Live updates arrive while another tab is open', (app) async {
    await app.tap(app.l10n.main_layout__library);
    app.server.addRecipe('Pancakes');
    await app.sendLiveUpdate(.NewRecipes);
    await app.sendLiveUpdate(.NewHighlights);

    await app.tap(app.l10n.main_layout__home);
    app.sees('Pancakes');
  });
}

/// Sends [update] and checks that each of the [expected] lists is loaded once.
Future<void> _expectLoaded(
  FlowApp app,
  SocketCommonType update,
  Set<String> expected,
) async {
  Map<String, int> count() => {
    for (final list in const [_recipes, _stories, _highlights])
      list: app.server.sent(list).length,
  };

  final before = count();
  await app.sendLiveUpdate(update);

  expect(count(), {
    for (final MapEntry(:key, :value) in before.entries)
      key: value + (expected.contains(key) ? 1 : 0),
  }, reason: '$update');
}
