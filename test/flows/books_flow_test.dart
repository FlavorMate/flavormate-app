import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'support/flow_app.dart';

/// The box of a book that contains the recipe.
final _checked = find.byWidgetPredicate(
  (it) => it is M3ECheckbox && (it.value ?? false),
);

void main() {
  setUpFlows();

  testFlow(
    'Creating a book and saving a recipe in it',
    looks: Look.values,
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.main_layout__library);
      await app.finds(l10n.library_page__on_empty);
      await app.step('No books');

      await app.tap(find.byType(M3EFab));
      await app.tap(l10n.btn_save);
      app.sees(l10n.validator__is_empty);
      await app.step('No name');
      await app.type(l10n.create_book_dialog__name, 'Breakfast');
      await app.tap(l10n.btn_save);
      app.sees('Breakfast');
      await app.step('Created');

      await app.tap('Breakfast');
      app
        ..sees(l10n.library_item_page__recipes_on_empty)
        ..sees(
          l10n.library_item_page__recipes_on_empty_hint(
            l10n.f_recipe_layout__save_recipe,
          ),
        )
        ..sees(l10n.library_item_info_header__private);
      await app.step('Empty book');
      await app.back();

      await app.tap(l10n.main_layout__home);
      await app.tap('Pancakes');
      await app.tap(l10n.f_recipe_layout__save_recipe);
      await app.step('Choose a book');
      await app.tap('Breakfast');
      app.sees(_checked);
      app.sees(l10n.categories_page__recipe_counter(1));
      await app.step('Saved');
      await app.systemBack();
      await app.back();

      await app.tap(l10n.main_layout__library);
      await app.step('Library');
      await app.tap('Breakfast');
      app.sees('Pancakes');
      await app.step('Book');
    },
  );

  testFlow(
    'Removing a recipe that was opened from the book',
    prepare: (server) => server.addBook(
      'Breakfast',
      recipes: [server.addRecipe('Pancakes'), server.addRecipe('Waffles')],
    ),
    (app) async {
      await app.openBook('Breakfast');
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__save_recipe);
      await app.tap('Breakfast');
      app.seesNot(_checked);
      expect(app.server.books.single['_recipes'], hasLength(1));
      await app.systemBack();
      await app.back();
      app.sees('Waffles');
      app.seesNot('Pancakes');
      await app.step('Removed');
    },
  );

  testFlow(
    'Renaming, sharing and deleting a book',
    prepare: (server) => server.addBook(
      'Breakfast',
      recipes: [server.addRecipe('Pancakes', photo: true)],
    ),
    (app) async {
      final l10n = app.l10n;
      final book = app.server.books.single;
      await app.openBook('Breakfast');

      await app.openMenu();
      await app.step('Menu');
      await app.tap(l10n.btn_edit);
      await app.type(l10n.edit_book_dialog__name, 'Brunch');
      await app.step('Rename');
      await app.tap(l10n.btn_save);
      app.sees('Brunch');
      app.sees(l10n.library_item_page__edit_book_success);
      expect(book['label'], 'Brunch');

      await app.openMenu();
      await app.tap(l10n.library_item_page__share);
      app.sees(l10n.library_item_info_header__public);
      expect(book['visible'], isTrue);
      await app.step('Shared');
      await app.openMenu();
      await app.tap(l10n.library_item_page__unshare);
      app.sees(l10n.library_item_info_header__private);
      await app.wait(const Duration(seconds: 5));

      await app.openMenu();
      await app.tap(l10n.btn_delete);
      app.sees(l10n.library_item_page__delete_book);
      await app.step('Delete the book?');
      await app.tap(l10n.btn_yes);
      expect(app.location, '/library');
      app.sees(l10n.library_page__on_empty);
      expect(app.server.books, isEmpty);
      expect(app.server.recipes, hasLength(1));
      await app.step('Deleted');
    },
  );

  testFlow(
    'Changing a book without a connection',
    prepare: (server) => server.addBook(
      'Breakfast',
      recipes: [server.addRecipe('Pancakes')],
    ),
    (app) async {
      final l10n = app.l10n;
      await app.openBook('Breakfast');
      app.server.online = false;

      await app.openMenu();
      await app.tap(l10n.btn_edit);
      await app.type(l10n.edit_book_dialog__name, 'Brunch');
      await app.tap(l10n.btn_save);
      app.sees(l10n.library_item_page__edit_book_failure);
      await app.step('Not renamed');

      // The new name is still there
      app.sees('Brunch');
      app.server.online = true;
      await app.tap(l10n.btn_save);
      app
        ..sees(l10n.library_item_page__edit_book_success)
        ..sees('Brunch');
      app.server.online = false;
      await app.wait(const Duration(seconds: 5));

      await app.openMenu();
      await app.tap(l10n.library_item_page__share);
      app.sees(l10n.common__save_on_error);
      app.sees('Pancakes');
      await app.wait(const Duration(seconds: 5));

      await app.openMenu();
      await app.tap(l10n.btn_delete);
      await app.tap(l10n.btn_yes);
      app.sees(l10n.library_item_page__delete_book_failure);
      app.sees('Pancakes');
      await app.step('Not deleted');
    },
  );

  testFlow(
    'Creating a book fails',
    prepare: (server) => server
      ..addBook('Breakfast')
      ..failNext('POST /v3/books'),
    (app) async {
      await app.tap(app.l10n.main_layout__library);
      await app.tap(find.byType(M3EFab));
      await app.tap(app.l10n.btn_save);
      app.sees(app.l10n.validator__is_empty);
      // The message disappears without saving again
      await app.type(app.l10n.create_book_dialog__name, 'Dinner');
      app.seesNot(app.l10n.validator__is_empty);

      await app.tap(app.l10n.btn_save);
      app.sees(app.l10n.common__save_on_error);
      await app.step('Not created');

      // The name is still there
      app.sees('Dinner');
      await app.tap(app.l10n.btn_save);
      app.seesNot(app.l10n.create_book_dialog__title);
      app
        ..sees('Breakfast')
        ..sees('Dinner');
      expect(app.server.books, hasLength(2));
    },
  );

  testFlow(
    'Saving a recipe in a book fails, then works',
    prepare: (server) => server
      ..addRecipe('Pancakes')
      ..addBook('Breakfast')
      ..failNext('PUT /v3/books/{bookId}/recipes/{recipeId}'),
    (app) async {
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__save_recipe);
      await app.tap('Breakfast');
      app.sees(app.l10n.common__save_on_error);
      app.seesNot(_checked);
      await app.step('Not saved');

      await app.tap('Breakfast');
      app.sees(_checked);
    },
  );

  testFlow(
    'Subscribing to a book of somebody else',
    looks: const [Look.phone, Look.tablet],
    prepare: (server) {
      server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
      server
        ..addBook(
          'Barbecue',
          username: 'ben',
          visible: true,
          recipes: [server.addRecipe('Steak', username: 'ben', photo: true)],
        )
        ..addBook('Secrets', username: 'ben');
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap('Steak');
      await app.tap('Ben Example');
      app.sees('Barbecue');
      app.seesNot('Secrets');
      await app.step('Profile');

      await app.tap('Barbecue');
      app.seesNot(Symbols.more_vert_rounded);
      await app.step('Not subscribed');
      await app.tap(l10n.library_item_page__subscribe);
      app.sees(l10n.library_item_page__unsubscribe);
      app.sees(l10n.library_item_info_header__subscribers(1));
      await app.step('Subscribed');

      await app.back();
      await app.back();
      await app.back();
      await app.tap(l10n.main_layout__library);
      app.sees('Barbecue');
      await app.step('Library');
      await app.tap('Barbecue');
      await app.tap(l10n.library_item_page__unsubscribe);
      app.sees(l10n.library_item_page__subscribe);
      await app.back();
      app.seesNot('Barbecue');
    },
  );

  testFlow(
    'An empty book of somebody else',
    prepare: (server) {
      server
        ..addAccount('ben', 'Ben Example', 'Correct-Horse-2')
        ..addRecipe('Steak', username: 'ben')
        ..addBook('Barbecue', username: 'ben', visible: true);
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap('Steak');
      await app.tap('Ben Example');
      await app.tap('Barbecue');
      app
        ..sees(l10n.library_item_page__recipes_on_empty)
        ..sees(l10n.library_item_info_header__public)
        ..sees('Ben Example');
      // Only the owner can add recipes
      app.seesNot(
        l10n.library_item_page__recipes_on_empty_hint(
          l10n.f_recipe_layout__save_recipe,
        ),
      );
      await app.tap(l10n.library_item_page__subscribe);
      app.sees(l10n.library_item_info_header__subscribers(1));
      await app.step('Subscribed');
    },
  );

  testFlow(
    'The recipes of a book could not be loaded',
    prepare: (server) => server
      ..addBook('Breakfast', recipes: [server.addRecipe('Pancakes')])
      ..failNext('GET /v3/books/{id}/recipes'),
    (app) async {
      await app.openBook('Breakfast');
      app
        ..sees(app.l10n.library_item_page__recipes_on_error)
        ..sees(app.l10n.library_item_info_header__private);
      await app.step('Error');
    },
  );

  testFlow(
    'A subscribed book becomes private',
    prepare: (server) {
      server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
      server.addBook(
        'Barbecue',
        username: 'ben',
        visible: true,
      )['_subscribers'] = [
        server.accounts.first['id'],
      ];
    },
    (app) async {
      await app.tap(app.l10n.main_layout__library);
      app.sees('Barbecue');
      app.server.books.single
        ..['visible'] = false
        ..['_subscribers'] = <Object?>[];
      await app.tap('Barbecue');
      app.sees(app.l10n.library_item_page__on_error);
      await app.step('Not available');
      await app.back();
      expect(app.location, '/library');
    },
  );

  testFlow(
    'Scrolling through a book with many recipes',
    prepare: (server) => server.addBook(
      'Everything',
      recipes: [
        for (var i = 10; i < 50; i++) server.addRecipe('Recipe $i'),
      ],
    ),
    (app) async {
      await app.openBook('Everything');
      app.sees('Recipe 10');
      await app.step('First recipes');
      await app.tap('Recipe 49');
      expect(app.location, startsWith('/recipes'));
      await app.back();
      app.sees('Recipe 49');
      await app.step('Last recipes');
    },
  );

  testFlow(
    'Sorting the books',
    prepare: (server) => server
      ..addBook('Cakes')
      ..addBook('Apples')
      ..addBook('Bread'),
    (app) async {
      List<String> titles() =>
          app.texts.where({'Cakes', 'Apples', 'Bread'}.contains).toList();
      final l10n = app.l10n;
      await app.tap(l10n.main_layout__library);
      expect(titles(), ['Apples', 'Bread', 'Cakes']);

      await app.tap(Symbols.filter_alt_rounded);
      await app.step('Sort');
      await app.tap(l10n.order_direction__descending);
      await app.tap(l10n.btn_apply);
      expect(titles(), ['Cakes', 'Bread', 'Apples']);
      await app.step('Descending');
    },
  );
}

extension on FlowApp {
  Future<void> openBook(String name) async {
    await tap(l10n.main_layout__library);
    await tap(name);
    expect(location, startsWith('/library/'));
  }

  Future<void> openMenu() => tap(Symbols.more_vert_rounded);
}
