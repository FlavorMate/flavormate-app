import 'dart:ui' show CheckedState;

import 'package:flavormate/presentation/common/dialogs/f_loading_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_label.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/recipe_steps.dart';

const _saveDraft = 'PUT /v3/recipe-drafts/{id}';

void main() {
  setUpFlows();

  testFlow(
    'Tapping buttons twice while the server is slow',
    prepare: (server) => server
      ..addDraft('Pancakes')
      ..addStory('How we discovered pancakes', server.addRecipe('Waffles')),
    (app) async {
      final l10n = app.l10n;

      await app.openEditor();
      await _tapTwice(app, find.byType(M3EFab), 'POST /v3/recipe-drafts');
      expect(app.server.drafts, hasLength(2));
      expect(app.location, startsWith('/recipe-editor/'));
      await app.back();

      await _tapTwice(
        app,
        find.byIcon(Symbols.delete_rounded).last,
        'DELETE /v3/recipe-drafts/{id}',
        confirm: true,
      );
      expect(app.location, '/recipe-editor');
      expect(app.server.drafts, hasLength(1));

      app.server.drafts.single['label'] = 'Pancakes';
      await app.tap(find.byType(M3EFab));
      await app.back();
      await app.tap('Pancakes');
      await app.tap(l10n.recipe_editor_item_page__ingredient_groups);
      await _tapTwice(app, find.byType(M3EExtendedFab), _saveDraft);
      await _tapTwice(app, find.byType(M3EExtendedFab), _saveDraft);
      final draft = app.server.drafts.firstWhere(
        (it) => it['label'] == 'Pancakes',
      );
      expect(draft['ingredientGroups'], hasLength(1));
      expect(draft['ingredientGroups'].single['ingredients'], hasLength(1));

      // Deleting returns to the page before, but not further
      await _tapTwice(
        app,
        Symbols.delete_rounded,
        _saveDraft,
        confirm: true,
      );
      app.sees(
        l10n.recipe_editor_item_ingredient_groups_item_page__add_ingredient,
      );
      expect(draft['ingredientGroups'].single['ingredients'], isEmpty);
    },
  );

  testFlow(
    'Recipes and stories while the server is slow',
    prepare: (server) {
      final recipe = server.addRecipe('Pancakes');
      server.addStory('How we discovered pancakes', recipe);
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap('Pancakes');

      await _tapTwice(
        app,
        l10n.recipes_item_action_button__edit,
        'POST /v3/recipes/{id}',
        menu: true,
      );
      expect(app.location, startsWith('/recipe-editor/'));
      await app.back();

      await _tapTwice(
        app,
        l10n.recipes_item_action_button__delete,
        'DELETE /v3/recipes/{id}',
        menu: true,
        confirm: true,
      );
      expect(app.location, '/home');
      expect(app.server.recipes, isEmpty);
    },
  );

  testFlow(
    'Creating a book while the server is slow',
    looks: const [Look.phone, Look.phoneGermanDark, Look.smallPhoneLargeText],
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.main_layout__library);
      await app.tap(find.byType(M3EFab));
      await app.type(l10n.create_book_dialog__name, 'Breakfast');

      app.server.failNext('POST /v3/books');
      await _tapTwice(app, l10n.btn_save, 'POST /v3/books');
      app.sees(l10n.common__save_on_error);
      app.sees(l10n.create_book_dialog__title);

      await _tapTwice(app, l10n.btn_save, 'POST /v3/books');
      expect(app.server.books, hasLength(1));
      app.seesNot(l10n.create_book_dialog__title);
    },
  );

  testFlow(
    'Changing the name while the server is slow',
    looks: const [Look.phone, Look.phoneGermanDark],
    (app) async {
      final l10n = app.l10n;
      await app.tap(find.text('A').last);
      await app.tap(l10n.home_account_dialog_account_section__manage_account);
      await app.tap(l10n.settings_account_page__change_display_name);
      await app.type(
        l10n.settings_account_display_name_page__display_name,
        'Anna B.',
      );
      final location = app.location;
      await _tapTwice(app, Symbols.save_rounded, 'PUT /v3/accounts/{id}');
      app.sees(l10n.settings_account_display_name_page__success);

      // The page can be used again right away
      await app.press(LogicalKeyboardKey.enter);
      expect(app.server.sent('PUT /v3/accounts/{id}'), hasLength(2));
      await app.back();
      expect(app.location, isNot(location));
    },
  );

  testFlow(
    'Choices are shown before they are saved',
    prepare: (server) => server.addDraft('Pancakes'),
    (app) async {
      final l10n = app.l10n;
      await app.openEditor();
      await app.tap('Pancakes');

      Future<void> choose(String label) async {
        await app.tap(label, wait: false);
        await app.tester.pump(const Duration(milliseconds: 20));
        expect(_isChecked(app, label), isTrue);
      }

      app.server.saveLatency = const Duration(seconds: 1);
      await app.tap(l10n.recipe_editor_item_page__diet);

      // The answer of the first choice doesn't change the second one
      await choose(l10n.diet__vegan);
      await choose(l10n.diet__meat);
      for (var i = 0; i < 80; i++) {
        await app.tester.pump(const Duration(milliseconds: 50));
        expect(_isChecked(app, l10n.diet__meat), isTrue);
        expect(_isChecked(app, l10n.diet__vegan), isFalse);
      }
      expect(app.draft['diet'], 'Meat');

      // Returns to the last saved one
      app.server.failNext(_saveDraft);
      await choose(l10n.diet__vegan);
      await app.wait();
      app.sees(l10n.common__save_on_error);
      expect(_isChecked(app, l10n.diet__meat), isTrue);
      expect(_isChecked(app, l10n.diet__vegan), isFalse);

      // Leaving doesn't cancel it
      await choose(l10n.diet__vegan);
      await app.back();
      await app.wait();
      expect(app.draft['diet'], 'Vegan');
      app.checkErrors();
    },
  );

  testFlow(
    'Rating a recipe while the server is slow',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      final l10n = app.l10n;
      int stars() => app.tester
          .widgetList<Icon>(find.byIcon(Symbols.star_rounded))
          .where((it) => it.size == null && it.fill == 1)
          .length;

      await app.tap('Pancakes');
      await app.finds(l10n.f_recipe_ratings__your_rating);
      final star = find.bySemanticsLabel(l10n.f_recipe_ratings__stars(4));
      app.server.saveLatency = const Duration(seconds: 1);

      app.server.failNext('PUT /v3/ratings/{recipeId}');
      await app.tap(star, wait: false);
      await app.tester.pump(const Duration(milliseconds: 20));
      expect(stars(), 4);
      await app.wait();
      app.sees(l10n.common__save_on_error);
      expect(stars(), 0);

      await app.tap(star, wait: false);
      for (var i = 0; i < 60; i++) {
        await app.tester.pump(const Duration(milliseconds: 50));
        expect(stars(), 4);
      }
    },
  );
}

/// Taps [target] with a slow server, then again, and tries to leave. Only one request
/// may be sent, and the button has to show its progress.
Future<void> _tapTwice(
  FlowApp app,
  Object target,
  String operation, {
  bool menu = false,
  bool confirm = false,
}) async {
  final before = app.server.sent(operation).length;
  final location = app.location;

  if (menu) await app.tap(Symbols.more_vert_rounded);
  if (confirm) await app.tap(target);

  app.server.saveLatency = const Duration(seconds: 1);
  final button = confirm ? app.l10n.btn_yes : target;
  final finder = switch (button) {
    final Finder it => it,
    final IconData it => find.byIcon(it),
    _ => find.text(button as String),
  };
  final position = app.tester.getCenter(finder.last);
  await app.tester.tapAt(position);
  await app.tester.pump(const Duration(milliseconds: 20));
  await app.tester.tapAt(position);
  await app.tester.pump(const Duration(milliseconds: 300));
  await app.tester.pump(const Duration(milliseconds: 300));

  expect(find.byType(FLoadingDialog), findsNothing);
  expect(_running, findsOneWidget, reason: 'No progress for $operation');
  await app.picture('Progress of $operation');

  // Going back waits, too
  await app.tester.binding.handlePopRoute();
  await app.tester.pump(const Duration(milliseconds: 50));
  expect(app.location, location);

  app.server.saveLatency = null;
  await app.wait();
  expect(app.server.sent(operation), hasLength(before + 1));
  expect(_running, findsNothing);
}

final _running = find.byWidgetPredicate(
  (it) =>
      it is FProgressIcon && it.isRunning ||
      it is FProgressLabel && it.isRunning,
);

bool _isChecked(FlowApp app, String label) =>
    app.tester
        .getSemantics(find.text(label))
        .getSemanticsData()
        .flagsCollection
        .isChecked ==
    CheckedState.isTrue;
