import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_loading_fade.dart';
import 'package:flavormate/presentation/common/widgets/f_photo_hero.dart';
import 'package:flavormate/presentation/features/recipes_item/recipes_item_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';

void main() {
  setUpFlows();

  test('Springs end at their target and only some swing past it', () {
    double highest(FSpring spring) => [
      for (var i = 0; i <= 1000; i++) spring.transform(i / 1000),
    ].reduce((a, b) => a > b ? a : b);

    for (final spring in [
      FSpring.spatial,
      FSpring.spatialFast,
      FSpring.spatialCalm,
      FSpring.effects,
    ]) {
      expect(spring.duration, lessThan(const Duration(seconds: 1)));
      // Without a jump at the end
      expect(spring.transform(0.999), closeTo(1, 0.002));
    }
    expect(highest(FSpring.spatial), greaterThan(1.01));
    expect(highest(FSpring.spatialFast), greaterThan(1.05));
    expect(highest(FSpring.spatialCalm), lessThanOrEqualTo(1));
    expect(highest(FSpring.effects), lessThanOrEqualTo(1));
  });

  testFlow(
    'A photo grows out of the page and returns to its place',
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      await app.tap('Pancakes');
      final thumbnail = app.tester.getRect(find.byType(FPhotoHero));
      const screen = Rect.fromLTWH(0, 0, 390, 844);

      /// Where the photo is while it moves.
      Future<List<Rect>> watch() async {
        final rects = <Rect>[];
        for (var i = 0; i < 60; i++) {
          await app.tester.pump(const Duration(milliseconds: 16));
          final flight = find.byWidgetPredicate(
            (it) => it.runtimeType.toString() == '_Flight',
          );
          if (flight.evaluate().isNotEmpty) {
            rects.add(app.tester.getRect(flight));
          }
        }
        return rects;
      }

      await app.tap(find.byType(FPhotoHero), wait: false);
      final opening = await watch();
      expect(opening.length, greaterThan(10));
      expect(opening.first.height, closeTo(thumbnail.height, 60));
      expect(opening.last.height, closeTo(screen.height, 5));
      await app.settle();
      app.seesNot('Pancakes');

      await app.tap(Symbols.close_rounded, wait: false);
      final closing = await watch();
      expect(closing.length, greaterThan(10));
      expect(closing.last.center.dy, closeTo(thumbnail.center.dy, 5));
      expect(closing.last.height, closeTo(thumbnail.height, 5));
      await app.settle();
      app.sees('Pancakes');

      // The keyboard closes it too
      await app.tap(find.byType(FPhotoHero));
      app.sees(Symbols.close_rounded);
      await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await app.settle();
      app.seesNot(Symbols.close_rounded);
      app.sees('Pancakes');
    },
  );

  testFlow(
    'A page fades in after loading, but not when it is refreshed',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      double lowestOpacity() => app.tester
          .widgetList<FadeTransition>(
            find.descendant(
              of: find.byType(FLoadingFade),
              matching: find.byType(FadeTransition),
            ),
          )
          .map((it) => it.opacity.value)
          .fold(1, (a, b) => a < b ? a : b);

      Future<double> watch() async {
        var lowest = 1.0;
        for (var i = 0; i < 40; i++) {
          await app.tester.pump(const Duration(milliseconds: 16));
          final opacity = lowestOpacity();
          if (opacity < lowest) lowest = opacity;
        }
        return lowest;
      }

      await app.tap('Pancakes', wait: false);
      await app.tester.pump(const Duration(milliseconds: 16));
      // A still image would hide the content until the transition is over
      expect(
        app.tester
            .widgetList<SnapshotWidget>(
              find.ancestor(
                of: find.byType(RecipesItemPage),
                matching: find.byType(SnapshotWidget),
              ),
            )
            .where((it) => it.controller.allowSnapshotting),
        isEmpty,
      );
      expect(await watch(), lessThan(0.5));
      expect(lowestOpacity(), 1);

      app.server.changeRecipe({'label': 'Waffles'});
      await app.sendLiveUpdate(.NewRecipes, wait: false);
      expect(await watch(), 1);
    },
  );

  testFlow(
    'Finished instructions are marked',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await app.tap('Pancakes');
      final number = find.semantics.byLabel('1.');

      await app.finds('1.');
      expect(number, isSemantics(isButton: true, isSelected: false));
      await app.tap('1.');
      expect(number, isSemantics(isButton: true, isSelected: true));
      app.sees(Symbols.check_rounded);
      app.seesNot('1.');
      await app.step('Finished');
    },
  );

  testFlow(
    'Tapping the title scrolls to the top',
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      await app.tap('Pancakes');
      final title = find.descendant(
        of: find.byType(FAppBar),
        matching: find.text('Pancakes'),
      );
      double offset() => app.tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('page-scrollable')),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;

      await app.finds('1.');
      expect(offset(), greaterThan(100));
      await app.tap(title);
      expect(offset(), 0);

      // At once if the device reduces motion
      app.tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await app.finds('1.');
      expect(offset(), greaterThan(100));
      await app.tap(title, wait: false);
      expect(offset(), 0);
    },
  );
}
