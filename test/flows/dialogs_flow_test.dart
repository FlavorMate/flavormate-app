import 'dart:convert';

import 'package:flavormate/data/models/core/auth/oidc/oidc_provider.dart';
import 'package:flavormate/presentation/common/dialogs/f_full_screen_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/features/auth/auth_page.dart';
import 'package:flavormate/presentation/features/auth/dialogs/login_oidc_link_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/open_api.dart';
import 'support/recipe_steps.dart';

const _allLooks = [
  Look.phone,
  Look.phoneGermanDark,
  Look.smallPhoneLargeText,
  Look.tablet,
];

void main() {
  setUpFlows();

  testFlow(
    'Closing the dialog for books',
    looks: _allLooks,
    prepare: (server) => server
      ..addRecipe('Pancakes')
      ..addBook('Breakfast'),
    (app) async {
      final l10n = app.l10n;
      final description = l10n.recipes_item_save_in_book_dialog__description;
      final isDialog = app.look == Look.tablet;

      Future<void> open() async {
        await app.tap(l10n.f_recipe_layout__save_recipe);
        app.sees(description);
      }

      await app.tap('Pancakes');
      await open();
      await app.step('Books');
      expect(
        find.byType(M3EDialog),
        isDialog ? findsOneWidget : findsNothing,
      );

      await app.tap(isDialog ? l10n.btn_close : Symbols.close_rounded);
      app.seesNot(description);

      await open();
      await app.press(LogicalKeyboardKey.escape);
      app.seesNot(description);

      await open();
      await app.systemBack();
      app.seesNot(description);

      await open();
      await app.tester.tapAt(const Offset(5, 300));
      await app.settle();
      isDialog ? app.seesNot(description) : app.sees(description);
      expect(app.location, startsWith('/recipes/'));
    },
  );

  testFlow(
    'A long list of books in a normal dialog',
    looks: const [.tablet],
    prepare: (server) {
      server.addRecipe('Pancakes');
      for (var i = 10; i < 60; i++) {
        server.addBook('Book $i');
      }
    },
    (app) async {
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__save_recipe);
      app.sees('Book 10');
      await app.finds('Book 59');
      await app.step('End of the list');
      app.sees(app.l10n.btn_close);
      await app.tap('Book 59');
      expect(
        app.server.books.where((it) => it['label'] == 'Book 59').single,
        containsPair('_recipes', hasLength(1)),
      );
    },
  );

  testFlow(
    'Giving a recipe to somebody else',
    looks: _allLooks,
    prepare: (server) {
      (server.accounts.single['roles'] as List).add('Admin');
      server
        ..addAccount('ben', 'Ben Example', 'password')
        ..addRecipe('Pancakes');
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap('Pancakes');
      await app.tap(Symbols.more_vert_rounded);
      await app.tap(l10n.recipes_item_action_button__transfer);
      await app.step('People');
      await app.tap(Symbols.filter_alt_rounded);
      app.sees(l10n.f_filter_dialog__title);
      await app.tap(l10n.btn_apply);
      await app.tap('Ben Example');
      app.sees(l10n.recipes_item_page__transfer_success);
    },
  );

  testFlow(
    'Turning the device while a dialog is open',
    looks: const [.tablet],
    prepare: (server) => server
      ..addRecipe('Pancakes')
      ..addBook('Breakfast'),
    (app) async {
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__save_recipe);
      expect(find.byType(M3EDialog), findsOneWidget);
      app.tester.view.physicalSize =
          Look.phone.size * app.tester.view.devicePixelRatio;
      await app.settle();
      expect(find.byType(M3EDialog), findsNothing);
      app.sees('Breakfast');
      await app.step('Narrow');
      await app.tap(Symbols.close_rounded);
    },
  );

  testFlow(
    'Entering nutrition',
    looks: _allLooks,
    (app) async {
      final l10n = app.l10n;
      final title = l10n
          .recipe_editor_item_ingredient_groups_item_ingredient_page_nutrition_picker__title;
      final custom = l10n
          .recipe_editor_item_ingredient_groups_item_ingredient_page_nutrition_picker__custom_title;
      final fields = find.descendant(
        of: find.byType(FFullScreenDialog),
        matching: find.byType(EditableText),
      );
      final question = l10n.common__discard_changes;
      // Filled fields have the same icon for clearing them
      final close = find.descendant(
        of: find.byType(FAppBar),
        matching: find.byIcon(Symbols.close_rounded),
      );

      Future<void> open() async {
        await app.tap(
          l10n.recipe_editor_item_ingredient_groups_item_ingredient_page__nutrition,
        );
        app.sees(custom);
      }

      await app.createDraft();
      await app.tap(l10n.recipe_editor_item_page__ingredient_groups);
      await app.tap(Symbols.add_rounded);
      await app.tap(
        l10n.recipe_editor_item_ingredient_groups_item_page__add_ingredient,
      );
      await app.type(
        l10n.recipe_editor_item_ingredient_groups_item_ingredient_page__amount,
        '100',
      );
      await app.type(
        l10n.recipe_editor_item_ingredient_groups_item_ingredient_page_unit_picker__title,
        'gram',
      );
      await app.tap(
        app.field(
          l10n.recipe_editor_item_ingredient_groups_item_ingredient_page__amount,
        ),
      );
      await app.wait();

      // Nothing to lose
      await open();
      app.sees(title);
      await app.step('Nutrition');
      await app.tap(close);
      app.seesNot(custom);

      Future<void> enter(String value) async {
        await app.tester.enterText(fields.first, value);
        await app.tester.pump();
      }

      // All ways out ask first
      await open();
      await enter('42');
      for (final leave in [
        () => app.tap(close),
        () => app.press(LogicalKeyboardKey.escape),
        app.systemBack,
      ]) {
        await leave();
        app.sees(question);
        await app.tap(l10n.btn_cancel);
        app
          ..seesNot(question)
          ..sees(custom);
      }
      await app.tap(close);
      await app.step('Question');
      await app.tap(l10n.btn_yes);
      app.seesNot(custom);
      expect(_nutritionOf(app), isNull);

      await open();
      await enter('42');
      await app.tap(l10n.btn_save);
      app.seesNot(custom);
      await app.wait();
      expect(_nutritionOf(app)?.values, contains(42));
    },
  );

  testFlow(
    'Full-screen dialogs slide up',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__guided_cooking, wait: false);

      double top() => app.tester.getTopLeft(find.byType(FFullScreenDialog)).dy;
      final positions = <double>[];
      for (var i = 0; i < 6; i++) {
        await app.tester.pump(const Duration(milliseconds: 30));
        positions.add(top());
      }
      expect(positions.first, inExclusiveRange(0, app.look.size.height));
      expect(
        positions,
        orderedEquals([...positions]..sort((a, b) => b.compareTo(a))),
      );
      await app.settle();
      expect(top(), 0);

      // Leaves right away instead of after a pause
      await app.tap(Symbols.close_rounded, wait: false);
      await app.tester.pump(const Duration(milliseconds: 100));
      expect(top(), greaterThan(app.look.size.height / 5));
      await app.settle();
      expect(find.byType(FFullScreenDialog), findsNothing);
    },
  );

  testFlow(
    'Tapping twice opens guided cooking once',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await app.tap('Pancakes');
      final button = app.l10n.f_recipe_layout__guided_cooking;
      await app.finds(button);
      final position = app.tester.getCenter(find.text(button));
      await app.tester.tapAt(position);
      await app.tester.pump(const Duration(milliseconds: 60));
      await app.tester.tapAt(position);
      await app.settle();
      expect(find.byType(FFullScreenDialog), findsOneWidget);
      await app.press(LogicalKeyboardKey.escape);
      expect(find.byType(FFullScreenDialog), findsNothing);
    },
  );

  testFlow(
    'The account panel',
    looks: _allLooks,
    (app) async {
      final l10n = app.l10n;
      final button = l10n.home_account_dialog_account_section__manage_account;
      final isPanel = app.look == Look.tablet;

      Future<void> open() async {
        await app.tap(find.text('A').last);
        app.sees(button);
      }

      await open();
      await app.step('Account');
      expect(
        find.byType(M3ESideSheet),
        isPanel ? findsOneWidget : findsNothing,
      );
      expect(find.bySemanticsLabel(l10n.btn_close), findsWidgets);
      if (!isPanel) expect(find.byType(FFullScreenDialog), findsOneWidget);
      await app.tap(Symbols.close_rounded);
      app.seesNot(button);

      await open();
      await app.press(LogicalKeyboardKey.escape);
      app.seesNot(button);

      await open();
      await app.systemBack();
      app.seesNot(button);

      if (isPanel) {
        await open();
        await app.tester.tapAt(const Offset(100, 400));
        await app.settle();
        app.seesNot(button);
      }

      await open();
      await app.tap(button);
      expect(app.location, '/settings/account');
    },
  );

  testFlow(
    'Linking a login',
    looks: _allLooks,
    startAt: .serverChosen,
    (app) async {
      final expiry = DateTime.now().add(const Duration(minutes: 5));
      String part(Json it) => base64Url.encode(utf8.encode(jsonEncode(it)));
      final token = [
        part({'alg': 'none'}),
        part({
          'name': 'Anna Example',
          'exp': expiry.millisecondsSinceEpoch ~/ 1000,
        }),
        '',
      ].join('.');

      openFullScreenDialog<void>(
        app.tester.element(find.byType(AuthPage)),
        builder: (_) => LoginOIDCLinkDialog(
          accessToken: token,
          provider: const OIDCProvider('Example', '', '', '', '', null),
        ),
      );
      await app.settle();
      app.sees(find.textContaining('Anna Example'));
      await app.step('Link');
      await app.tap(Symbols.close_rounded);
      expect(find.byType(LoginOIDCLinkDialog), findsNothing);
    },
  );
}

Json? _nutritionOf(FlowApp app) =>
    app.draft['ingredientGroups'].single['ingredients'].single['nutrition']
        as Json?;
