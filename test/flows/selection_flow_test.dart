import 'dart:ui' show CheckedState;

import 'package:flavormate/data/models/shared/enums/diet.dart';
import 'package:flavormate/presentation/common/widgets/f_chip.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliding_panel_kit/sliding_panel_kit.dart';

import 'support/flow_app.dart';
import 'support/recipe_steps.dart';
import 'support/simulated_server.dart';

void main() {
  setUpFlows();

  testFlow(
    'Choosing a diet with the keyboard and a screen reader',
    prepare: (server) => server.addDraft('Pancakes'),
    (app) async {
      await app.openEditor();
      await app.tap('Pancakes');
      await app.tap(app.l10n.recipe_editor_item_page__diet);
      await app.step('Diet');

      final name = app.l10n.diet__vegan;
      SemanticsNode row() => app.tester.getSemantics(find.text(name));
      Matcher isOption({required bool isChecked}) => isSemantics(
        hasCheckedState: true,
        isChecked: isChecked,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      );

      // One element per row, not one for the row and one for its radio button
      expect(find.semantics.byLabel(name), findsOne);
      expect(row(), isOption(isChecked: false));

      await app.focus(
        find
            .ancestor(
              of: find.text(name),
              matching: find.byType(FocusableActionDetector),
            )
            .first,
      );
      await app.press(LogicalKeyboardKey.enter);
      expect(row(), isOption(isChecked: true));
      expect(app.draft['diet'], Diet.Vegan.name);
      await app.step('Chosen');
    },
  );

  testFlow(
    'Books are announced as checkboxes',
    prepare: (server) => server
      ..addRecipe('Pancakes')
      ..addBook('Breakfast'),
    (app) async {
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__save_recipe);

      SemanticsNode row() => app.tester.getSemantics(find.text('Breakfast'));
      expect(row(), isSemantics(hasCheckedState: true, isChecked: false));
      await app.tap('Breakfast');
      expect(row(), isSemantics(hasCheckedState: true, isChecked: true));
    },
  );

  testFlow(
    'Only chips that open something can be tapped',
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await app.tap('Pancakes');
      final diet = find.widgetWithText(FChip, app.l10n.diet__vegetarian);
      final course = find.widgetWithText(FChip, app.l10n.course__main_dish);
      await app.finds(app.l10n.f_recipe_categories__title);
      for (final chip in [diet, course]) {
        expect(
          app.tester.getSemantics(chip),
          isSemantics(hasTapAction: false, isButton: false),
        );
        // Not faded like something disabled
        expect(
          app.tester
              .widget<Text>(
                find.descendant(of: chip, matching: find.byType(Text)),
              )
              .style
              ?.color
              ?.a,
          1,
        );
      }
    },
  );

  testFlow(
    'Checking off ingredients while cooking',
    looks: const [.phone, .tablet],
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__guided_cooking);
      if (app.look == Look.phone) {
        await app.drag(
          find.byType(SlidingPanelHandle),
          const Offset(0, -500),
        );
        await app.tap(app.l10n.f_recipe_ingredients);
      }

      final box = find.byType(M3ECheckbox);
      await app.finds(box);
      // Not squashed by the table
      expect(app.tester.getSize(box), const Size.square(40));
      expect(
        find.semantics.byPredicate(
          (it) =>
              it.label == 'Flour' &&
              it.flagsCollection.isChecked == CheckedState.isFalse,
        ),
        findsOne,
      );
      await app.tap(box);
      expect(app.tester.widget<M3ECheckbox>(box).value, isTrue);
      await app.step('Checked off');
    },
  );

  testFlow(
    'Messages float above the page',
    looks: const [.phone, .smallPhoneLargeText, .tablet],
    prepare: (server) => server
      ..addRecipe('Pancakes')
      ..addBook('Breakfast')
      ..failNext('PUT /v3/books/{bookId}/recipes/{recipeId}'),
    (app) async {
      await app.tap('Pancakes');
      await app.tap(app.l10n.f_recipe_layout__save_recipe);
      await app.tap('Breakfast');

      final message = find.descendant(
        of: find.byType(SnackBar),
        matching: find.byType(Material),
      );
      final area = app.tester.getRect(message.first);
      final screen =
          app.tester.view.physicalSize / app.tester.view.devicePixelRatio;
      expect(area.width, lessThanOrEqualTo(600));
      expect(area.left, greaterThan(0));
      expect(area.center.dx, closeTo(screen.width / 2, 1));
      expect(area.bottom, lessThan(screen.height));
      // The shadow is outside of the message
      expect(
        app.tester
            .widgetList<ClipRect>(
              find.ancestor(
                of: message.first,
                matching: find.descendant(
                  of: find.byType(SnackBar),
                  matching: find.byType(ClipRect),
                ),
              ),
            )
            .where((it) => it.clipBehavior != Clip.none),
        isEmpty,
      );
      await app.step('Message');
    },
  );

  testFlow(
    'The current page has a filled icon',
    looks: const [.phone, .smallPhoneLargeText, .tablet],
    (app) async {
      double? fill(IconData icon) => app.tester
          .widget<Icon>(
            find
                .descendant(
                  of: find.byWidgetPredicate(
                    (it) => it is M3ENavigationBar || it is M3ENavigationRail,
                  ),
                  matching: find.byIcon(icon),
                )
                .first,
          )
          .fill;

      expect(fill(Symbols.home_rounded), 1);
      expect(fill(Symbols.newsstand_rounded), isNot(1));
      await app.tap(app.l10n.main_layout__library);
      expect(fill(Symbols.home_rounded), isNot(1));
      expect(fill(Symbols.newsstand_rounded), 1);
      await app.step('Library');
    },
  );

  testFlow(
    'Scrolling the quick actions with the mouse',
    startAt: StartAt.serverChosen,
    (app) async {
      final l10n = app.l10n;
      await app.type(
        l10n.login_username_text_field__label,
        SimulatedServer.username,
      );
      await app.tap(l10n.btn_continue);
      await app.type(
        l10n.login_password_text_field__label,
        SimulatedServer.password,
      );

      // The scrollbar only appears for a mouse
      await app.tester.tap(app.button(l10n.btn_login), kind: .mouse);
      await app.wait();
      expect(app.location, '/home');

      final bar = find.byType(M3EScrollbar);
      expect(bar, findsOne);
      double offset() => app.tester
          .state<ScrollableState>(
            find.descendant(of: bar, matching: find.byType(Scrollable)),
          )
          .position
          .pixels;
      expect(offset(), 0);
      await app.step('Scrollbar');

      final area = app.tester.getRect(bar);
      await app.tester.dragFrom(
        area.bottomLeft + const Offset(40, -6),
        const Offset(400, 0),
        kind: .mouse,
      );
      await app.settle();
      expect(offset(), greaterThan(50));
      await app.step('Scrolled');
    },
  );
}
