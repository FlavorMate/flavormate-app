import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_durations/widgets/recipe_editor_item_durations_page_duration_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/recipe_steps.dart';

void main() {
  setUpFlows();

  testFlow(
    'Creating and publishing a recipe',
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;

      await app.openEditor();
      app.sees(l10n.recipe_editor_page__on_empty);
      await app.step('No drafts');

      await app.tap(Symbols.add_rounded);
      await app.step('New draft');

      await app.openPreview();
      app.sees(
        l10n.recipe_editor_item_page__not_complete(
          [
            l10n.recipe_editor_item_page__common,
            l10n.recipe_editor_item_page__serving,
            l10n.recipe_editor_item_page__durations,
            l10n.recipe_editor_item_page__ingredient_groups,
            l10n.recipe_editor_item_page__instruction_groups,
            l10n.recipe_editor_item_page__course,
            l10n.recipe_editor_item_page__diet,
          ].join(', '),
        ),
      );
      await app.step('Not complete');

      await app.enterCommon('Pancakes', 'Fluffy and quick');

      await app.inPage(l10n.recipe_editor_item_page__media, () async {
        await app.step('No photos');
        await app.addPhoto();
        await app.addPhoto();
        await app.step('Photos');
        final files = [for (final it in app.draft['files'] as List) it['id']];
        expect(app.draft['cover']['id'], files.last);

        await app.openPhotoMenu(0);
        await app.step('Photo menu');
        await app.tap(l10n.recipe_editor_item_files_page__set_cover);
        expect(app.draft['cover']['id'], files.first);

        await app.drag(
          find.byIcon(Symbols.reorder_rounded).first,
          const Offset(0, 160),
        );
        expect(
          [for (final it in app.draft['files'] as List) it['id']],
          files.reversed,
        );
        expect(app.draft['cover']['id'], files.first);
        await app.step('Photos reordered');
      });

      await app.inPage(l10n.recipe_editor_item_page__durations, () async {
        await app.finds(l10n.recipe_editor_item_durations_page__not_set);
        await app.tap(l10n.recipe_editor_item_durations_page__cook_time);
        await app.type(l10n.time__minutes_long, '25');
        await app.step('Duration');
        await app.tap(l10n.btn_save);
        expect(
          find.byType(RecipeEditorItemDurationsPageDurationPicker),
          findsNothing,
        );
        await app.finds('25 ${l10n.time__minutes_short}');
        expect(app.draft['cookTime'], 'PT25M');
        await app.step('Durations');
      });

      await app.inPage(l10n.recipe_editor_item_page__serving, () async {
        await app.type(l10n.recipe_editor_item_serving_page__amount, '4');
        await app.type(
          l10n.recipe_editor_item_serving_page__label,
          'servings',
        );
        await app.wait();
        await app.step('Serving');
      });

      await app.inPage(l10n.recipe_editor_item_page__ingredient_groups, () async {
        await app.step('No ingredient groups');
        await app.tap(Symbols.add_rounded);
        await app.tap(
          l10n.recipe_editor_item_ingredient_groups_item_page__add_ingredient,
        );
        await app.type(
          l10n.recipe_editor_item_ingredient_groups_item_ingredient_page__amount,
          '250',
        );
        final unit = l10n
            .recipe_editor_item_ingredient_groups_item_ingredient_page_unit_picker__title;
        await app.type(unit, 'gram');
        await app.settle();
        await app.step('Choosing a unit');
        await app.tap(find.textContaining(RegExp('^[Gg]ramm?\$')).last);
        await app.tester.enterText(
          find
              .descendant(
                of: app.field(
                  l10n.recipe_editor_item_ingredient_groups_item_ingredient_page__label,
                ),
                matching: find.byType(EditableText),
              )
              .last,
          'Flour',
        );
        await app.wait();
        await app.step('Ingredient');
        await app.back();
        await app.step('Ingredient group');
        await app.back();
        await app.step('Ingredient groups');
      });

      await app.inPage(
        l10n.recipe_editor_item_page__instruction_groups,
        () async {
          await app.tap(Symbols.add_rounded);
          await app.tap(
            l10n.recipe_editor_item_instruction_groups_item_page__add_instruction,
          );
          await app.tester.enterText(
            find.byType(EditableText).last,
            'Mix everything and bake it in a pan.',
          );
          await app.wait();
          await app.step('Instruction');
          await app.back();
          await app.step('Instruction group');
          await app.back();
        },
      );

      await app.inPage(l10n.recipe_editor_item_page__course, () async {
        await app.tap(l10n.course__dessert);
        await app.step('Course');
      });

      await app.inPage(l10n.recipe_editor_item_page__diet, () async {
        await app.tap(l10n.diet__vegetarian);
        await app.step('Diet');
      });

      await app.inPage(l10n.recipe_editor_item_page__tags, () async {
        await app.type(l10n.recipe_editor_item_tags__add_tag, 'breakfast');
        await app.tester.testTextInput.receiveAction(TextInputAction.done);
        await app.settle();
        expect(app.draft['tags'], ['breakfast']);
        await app.step('Tags');
      });

      await app.inPage(l10n.recipe_editor_item_page__categories, () async {
        final german = app.look.language == 'de';
        await app.tap(german ? 'Anlass' : 'Occasion');
        await app.tap(german ? 'Geburtstag' : 'Birthday');
        await app.wait();
        expect(app.draft['categories'], hasLength(1));
        await app.step('Categories');
      });

      await app.inPage(l10n.recipe_editor_item_page__origin, () async {
        await app.type(
          l10n.recipe_editor_item_origin_page__label,
          'https://example.com/pancakes',
        );
        await app.wait();
        expect(app.draft['url'], 'https://example.com/pancakes');
        await app.step('Origin');
      });

      await app.step('Complete');

      await app.openPreview();
      app.sees('Pancakes');
      await app.step('Preview');

      await app.publish();
      app.sees(l10n.recipe_editor_item_preview_page__upload_success);
      await app.step('Published');

      final recipe = app.server.recipes.single;
      expect(recipe['label'], 'Pancakes');
      expect(recipe['files'], hasLength(2));
      expect(recipe['cover'], (recipe['files'] as List).last);
      expect(app.server.drafts, isEmpty);

      // The new recipe can be found everywhere
      await app.tap(l10n.home_quick_actions__all_recipes);
      app.sees('Pancakes');
      await app.step('All recipes');
      await app.tap('Pancakes');
      app.sees('Pancakes');
      await app.step('Recipe');
    },
  );
}
