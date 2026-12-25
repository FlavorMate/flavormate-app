import 'package:flavormate/presentation/common/widgets/f_chip.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/features/home/widgets/home_app_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';

void main() {
  setUpFlows();

  testFlow(
    'Searching everything',
    looks: Look.values,
    prepare: (server) {
      server.addAccount('berry', 'Berry Baker', 'Correct-Horse-2');
      final recipe = server.addRecipe(
        'Berry cake',
        photo: true,
        tags: ['berries'],
      );
      server.addBook('Berry book', recipes: [recipe]);
    },
    (app) async {
      final l10n = app.l10n;
      await app.openSearch();
      await app.step('Nothing entered');
      await app.enter('berr');
      app
        ..sees('Berry cake')
        ..sees('Berry book')
        ..sees('Berry Baker')
        ..sees('berries');
      await app.step('Suggestions');

      // There is only one button for clearing the text
      await app.tap(Symbols.close_rounded);
      app
        ..seesNot('Berry cake')
        ..seesNot(Symbols.close_rounded);
      await app.enter('berr');

      await app.submit();
      expect(app.location, '/search');
      app.sees('berr');
      await app.step('Results');

      for (final (name, page) in const [
        ('berries', '/tags/'),
        ('Berry book', '/library/'),
        ('Berry cake', '/recipes/'),
        ('Berry Baker', '/accounts/'),
      ]) {
        await app.tap(name);
        expect(app.location, startsWith(page));
        await app.back();
      }

      await app.back();
      await app.openSearch();
      app.sees('berr');
      await app.step('Recent searches');
      await app.tap('berr');
      await app.wait();
      expect(app.location, '/search');
      app.sees(l10n.search_page__title);
    },
  );

  testFlow(
    'Opening suggestions directly',
    prepare: (server) {
      server.addAccount('berry', 'Berry Baker', 'Correct-Horse-2');
      final recipe = server.addRecipe('Berry cake', tags: ['berries']);
      server
        ..addBook('Berry book', recipes: [recipe])
        ..addStory('Berry season', recipe);
    },
    (app) async {
      final l10n = app.l10n;
      for (final (name, type, page) in [
        ('berries', l10n.search__tag, '/tags/'),
        ('Berry book', l10n.search__book, '/library/'),
        ('Berry cake', l10n.search__recipe, '/recipes/'),
        ('Berry season', l10n.search__story, '/stories/'),
        ('Berry Baker', l10n.search__account, '/accounts/'),
      ]) {
        await app.openSearch();
        await app.enter('berr');
        final suggestion = find.widgetWithText(FTile, name);
        expect(
          find.descendant(of: suggestion, matching: find.text(type)),
          findsOneWidget,
        );
        await app.tap(suggestion);
        expect(app.location, startsWith(page));
        await app.step(type);
        await app.back();
        expect(app.location, '/home');
      }

      // Opened suggestions are also recent searches
      await app.openSearch();
      app.seesNot(l10n.search__recipe);
      await app.tap('Berry cake');
      await app.wait();
      expect(app.location, '/search');
      app.sees('Berry cake');
    },
  );

  testFlow(
    'Filtering the results',
    prepare: (server) => server.addBook(
      'Berry book',
      recipes: [server.addRecipe('Berry cake')],
    ),
    (app) async {
      final l10n = app.l10n;
      await app.search('berry');
      await app.tap(Symbols.filter_alt_rounded);
      for (final source in [
        l10n.search__account,
        l10n.search__category,
        l10n.search__recipe,
        l10n.search__story,
        l10n.search__tag,
      ]) {
        await app.tap(app.chip(source));
      }
      await app.step('Filter');
      await app.tap(l10n.btn_apply);
      await app.wait();
      app
        ..sees('Berry book')
        ..seesNot('Berry cake');
      await app.step('Only books');

      await app.tap(Symbols.filter_alt_rounded);
      await app.tap(app.chip(l10n.search__book));
      await app.tap(l10n.btn_apply);
      await app.wait();
      await app.step('Nothing selected');
    },
  );

  testFlow(
    'Filtering after scrolling down',
    prepare: (server) {
      for (var i = 10; i < 60; i++) {
        server.addRecipe('Berry cake $i');
      }
      server.addBook('A berry book for everybody');
    },
    (app) async {
      final l10n = app.l10n;
      await app.search('berry');
      await app.finds('Berry cake 40');
      await app.tester.fling(
        find.byType(CustomScrollView).last,
        const Offset(0, 6000),
        9000,
      );
      await app.settle();
      await app.tap(Symbols.filter_alt_rounded);
      await app.tap(app.chip(l10n.search__recipe));
      await app.tap(l10n.btn_apply);
      await app.wait();
      app.sees('A berry book for everybody');
      await app.step('Only the book');
    },
  );

  testFlow('Nothing found', (app) async {
    await app.openSearch();
    await app.enter('xyz');
    await app.step('No suggestions');
    await app.submit();
    app.sees(app.l10n.f_search_no_result__title);
    await app.step('No results');
  });

  testFlow(
    'Searching without a connection',
    prepare: (server) => server.addRecipe('Berry cake'),
    (app) async {
      final l10n = app.l10n;
      await app.openSearch();
      app.server.online = false;
      await app.enter('berry');
      app.sees(l10n.home_search_bar__search_on_error);
      await app.step('No suggestions');

      await app.submit();
      app.sees(l10n.f_search_error__title);
      await app.step('No results');

      app.server.online = true;
      await app.tester.enterText(find.byType(EditableText).last, 'berry c');
      await app.wait();
      app.sees('Berry cake');
    },
  );

  testFlow(
    'Typing quickly only sends the last text',
    prepare: (server) => server.addRecipe('Berry cake'),
    (app) async {
      await app.openSearch();
      for (final text in const ['b', 'be', 'ber', 'berr', 'berry']) {
        await app.tester.enterText(find.byType(EditableText).last, text);
        await app.tester.pump(const Duration(milliseconds: 80));
      }
      await app.wait();
      app.sees('Berry cake');
      expect(app.server.sent('GET /v3/search'), hasLength(1));
    },
  );

  testFlow('Deleting a recent search', (app) async {
    await app.search('cake');
    await app.back();
    await app.search('soup');
    await app.back();
    await app.openSearch();
    app.sees('cake');
    await app.tap(find.byIcon(Symbols.delete_rounded).first);
    app
      ..sees('cake')
      ..seesNot('soup');
  });

  testFlow(
    'Searching with the keyboard',
    prepare: (server) => server
      ..addRecipe('Berry cake')
      ..addRecipe('Berry pie'),
    (app) async {
      await app.openSearch();
      await app.enter('berr');
      await app.step('Suggestions');
      app.sees('Berry pie');

      final row = find.ancestor(
        of: find.text('Berry cake'),
        matching: find.byType(FocusableActionDetector),
      );
      await app.focus(row.first);
      await app.press(LogicalKeyboardKey.enter);
      expect(app.location, startsWith('/recipes/'));

      // The searched name is now in the history
      await app.back();
      await app.openSearch();
      app.sees('Berry cake');
      await app.step('History');
      await app.tap(Symbols.delete_rounded);
      expect(find.text('Berry cake').hitTestable(), findsNothing);
    },
  );

  testFlow(
    'The search bar of the home page',
    looks: Look.values,
    prepare: (server) {
      for (var i = 0; i < 12; i++) {
        final recipe = server.addRecipe('Recipe $i', photo: true);
        if (i < 3) server.addStory('Story $i', recipe);
        server.highlights.add(recipe);
      }
    },
    (app) async {
      final bar = find.byType(HomeAppBar);
      Color? color(Finder parent) => app.tester
          .widget<Material>(
            find.descendant(of: parent, matching: find.byType(Material)).first,
          )
          .color;
      final field = find.byType(M3ESearchBar);
      final scheme = Theme.of(app.tester.element(field)).colorScheme;

      expect(color(find.byType(AppBar)), scheme.surface);
      final fieldColor = color(field);
      await app.step('At the top');

      await app.tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -150),
      );
      await app.settle();
      expect(color(find.byType(AppBar)), scheme.surfaceContainer);
      expect(color(field), isNot(fieldColor));
      expect(color(field), isNot(scheme.surfaceContainer));
      expect(bar, findsOneWidget);
      await app.step('Scrolled');

      // Opens out of the bar
      await app.tester.tap(field);
      await app.tester.pump();
      await app.tester.pump(const Duration(milliseconds: 60));
      await app.picture('Opening');
      await app.settle();
      await app.step('Open');
      await app.tap(Symbols.arrow_back_rounded);
      await app.step('Closed');
    },
  );

  testFlow('Opening the search with the keyboard and a screen reader', (
    app,
  ) async {
    final field = find.byType(M3ESearchBar);
    final hint = app.tester.widget<M3ESearchBar>(field).hintText!;
    final nodes = find.semantics.byLabel(RegExp(RegExp.escape(hint)));
    expect(nodes, findsOne);
    expect(nodes, isSemantics(isButton: true, hasTapAction: true));
    expect(
      find.semantics.byPredicate((it) => it.flagsCollection.isTextField),
      findsNothing,
    );

    await app.focus(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    await app.step('Focused');
    await app.press(LogicalKeyboardKey.enter);
    await app.enter('cake');
    await app.submit();
    expect(app.location, '/search');
  });

  testFlow(
    'Going back to the search field of a long list',
    looks: const [Look.phone, Look.smallPhoneLargeText, Look.tablet],
    prepare: (server) {
      for (var i = 10; i < 60; i++) {
        server.addRecipe('Berry cake $i', photo: true);
      }
    },
    (app) async {
      await app.search('berry');
      final list = find.byType(CustomScrollView).last;
      // More results are loaded while scrolling
      for (var i = 0; i < 6; i++) {
        await app.tester.drag(list, const Offset(0, -500));
        await app.settle();
      }
      app.seesNot(find.byType(SearchBar));

      // It reappears right away, and not only at the top
      await app.drag(list, const Offset(0, 120));
      app.sees(find.byType(SearchBar));
      await app.step('Search field');
    },
  );
}

extension on FlowApp {
  Future<void> openSearch() async {
    await tap(find.byType(M3ESearchBar));
  }

  Future<void> enter(String text) async {
    await tester.enterText(find.byType(EditableText).last, text);
    await wait();
  }

  Future<void> submit() async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await wait();
  }

  Future<void> search(String text) async {
    await openSearch();
    await enter(text);
    await submit();
    expect(location, '/search');
  }

  Finder chip(String label) => find.widgetWithText(FChip, label);
}
