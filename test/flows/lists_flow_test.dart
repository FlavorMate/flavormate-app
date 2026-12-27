import 'package:flavormate/presentation/common/widgets/f_sortable_list/f_sortable_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_loading.dart';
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
    'Sorting the parts of a recipe',
    looks: const [
      Look.phone,
      Look.phoneGermanDark,
      Look.smallPhoneLargeText,
      Look.tablet,
    ],
    prepare: _addDraft,
    (app) async {
      final l10n = app.l10n;
      await app.openEditor();
      await app.tap('Pancakes');

      for (final (page, groups, items, first, last) in [
        (
          l10n.recipe_editor_item_page__ingredient_groups,
          'ingredientGroups',
          'ingredients',
          'Dough',
          'Flour',
        ),
        (
          l10n.recipe_editor_item_page__instruction_groups,
          'instructionGroups',
          'instructions',
          'Bake',
          'Heat the pan',
        ),
      ]) {
        List<Object?> saved(List rows) => [
          for (final it in [
            ...rows.cast<Json>(),
          ]..sort((a, b) => (a['index'] as int).compareTo(b['index'] as int)))
            it['label'],
        ];
        List groupRows() => app.draft[groups] as List;

        await app.inPage(page, () async {
          final before = _labels(app);
          expect(before.first, first);
          await app.step(groups);
          await app.drag(_handle(0), _distance(app, 0, 1));
          expect(_labels(app), before.reversed);
          expect(saved(groupRows()), before.reversed);

          await app.inPage(first, () async {
            final before = _labels(app);
            expect(before.first, contains(last));
            await app.drag(_handle(0), _distance(app, 0, 2));
            expect(_labels(app), [...before.skip(1), before.first]);
            await app.step(items);

            final group = groupRows().cast<Json>().firstWhere(
              (it) => it['label'] == first,
            );
            expect(saved(group[items] as List).last, last);
          });
        });
      }
    },
  );

  testFlow(
    'Sorting several times while the server is slow',
    prepare: _addDraft,
    (app) async {
      await app.openEditor();
      await app.tap('Pancakes');
      await app.tap(app.l10n.recipe_editor_item_page__ingredient_groups);
      await app.tap('Dough');
      final [flour, milk, eggs] = _labels(app);

      // The list is loaded again before the second change is saved
      app.server.saveLatency = const Duration(milliseconds: 1500);
      await _drag(app, 0, 2);
      expect(_labels(app), [milk, eggs, flour]);
      await _drag(app, 0, 1);

      // The answers of the first change don't bring back an older order
      for (var i = 0; i < 100; i++) {
        await app.tester.pump(const Duration(milliseconds: 50));
        expect(_labels(app), [eggs, milk, flour]);
        expect(find.byType(FLoading), findsNothing);
      }
      expect(app.server.sent(_save), hasLength(2));
      await app.wait();

      // Leaving doesn't cancel saving
      await _drag(app, 0, 2);
      await app.tester.pump(const Duration(milliseconds: 400));
      await app.back();
      await app.wait();
      await app.tap('Dough');
      expect(_labels(app), [milk, flour, eggs]);
      app.checkErrors();
    },
  );

  testFlow(
    'Saving a new order fails',
    prepare: _addDraft,
    (app) async {
      final l10n = app.l10n;
      await app.openEditor();
      await app.tap('Pancakes');

      for (final (page, group) in [
        (l10n.recipe_editor_item_page__ingredient_groups, 'Dough'),
        (l10n.recipe_editor_item_page__instruction_groups, 'Bake'),
      ]) {
        await app.inPage(page, () async {
          for (final open in [false, true]) {
            if (open) await app.tap(group);

            final before = _labels(app);
            app.server.failNext(_save);
            await app.drag(_handle(0), _distance(app, 0, 1));
            app.sees(l10n.common__save_on_error);
            expect(_labels(app), before);

            await app.drag(_handle(0), _distance(app, 0, 1));
            expect(_labels(app).take(2), before.take(2).toList().reversed);
            if (open) await app.back();
          }
        });
      }
    },
  );
}

List<String> _labels(FlowApp app) => [
  for (final it in app.tester.widgetList<FSortableTile>(
    find.byType(FSortableTile),
  ))
    it.label,
];

Finder _handle(int index) => find.byIcon(Symbols.reorder_rounded).at(index);

/// How far a row has to be dragged. The rows are higher with large text.
Offset _distance(FlowApp app, int from, int to) =>
    app.tester.getCenter(_handle(to)) -
    app.tester.getCenter(_handle(from)) +
    const Offset(0, 8);

/// Drags a row without waiting for the server.
Future<void> _drag(FlowApp app, int from, int to) async {
  final distance = _distance(app, from, to);
  final gesture = await app.tester.startGesture(
    app.tester.getCenter(_handle(from)),
  );
  await app.tester.pump(const Duration(milliseconds: 100));
  for (var i = 0; i < 10; i++) {
    await gesture.moveBy(distance / 10);
    await app.tester.pump(const Duration(milliseconds: 20));
  }
  await gesture.up();
  for (var i = 0; i < 15; i++) {
    await app.tester.pump(const Duration(milliseconds: 20));
  }
}

void _addDraft(SimulatedServer server) {
  Json row(int index, String label, [Json more = const {}]) => {
    'id': server.newId(),
    'index': index,
    'label': label,
    ...more,
  };

  Json ingredient(int index, String label, double? amount) => row(
    index,
    label,
    {'amount': amount, 'unit': null, 'nutrition': null},
  );

  server.addDraft('Pancakes')
    ..['ingredientGroups'] = [
      row(0, 'Dough', {
        'ingredients': [
          ingredient(0, 'Flour', 250),
          ingredient(1, 'Milk', null),
          ingredient(2, 'Eggs', 2),
        ],
      }),
      row(1, 'Topping', {
        'ingredients': [ingredient(0, 'Maple syrup', null)],
      }),
    ]
    ..['instructionGroups'] = [
      row(0, 'Bake', {
        'instructions': [
          row(0, 'Heat the pan'),
          row(1, 'Pour in a ladle of dough and wait until bubbles appear'),
          row(2, 'Flip it'),
        ],
      }),
      row(1, 'Serve', {'instructions': <Object>[]}),
    ];
}
