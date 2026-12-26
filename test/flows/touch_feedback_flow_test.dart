import 'package:flavormate/presentation/common/widgets/f_chip.dart';
import 'package:flavormate/presentation/common/widgets/f_tap_overlay.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/recipe_steps.dart';

void main() {
  setUpFlows();

  testFlow(
    'Screen readers read each recipe once',
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      final node = find.semantics.byLabel(RegExp('^Pancakes'));
      expect(node, findsOne);
      expect(node, isSemantics(isButton: true, hasTapAction: true));
    },
  );

  testFlow(
    'Opening a recipe and its photo with the keyboard',
    looks: const [.phone, .phoneGermanDark],
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      final photo = find.byType(FTapOverlay);

      // The frame that shows where the keyboard is
      final frame = find.descendant(
        of: photo,
        matching: find.byWidgetPredicate(
          (it) =>
              it is DecoratedBox &&
              it.decoration is BoxDecoration &&
              (it.decoration as BoxDecoration).border != null,
        ),
      );
      expect(frame, findsNothing);

      await app.focus(photo);
      expect(frame, findsOne);
      await app.step('Recipe');
      await app.press(LogicalKeyboardKey.enter);
      expect(app.location, startsWith('/recipes/'));

      await app.focus(photo);
      await app.step('Photo');
      await app.press(LogicalKeyboardKey.enter);
      app.seesNot('Pancakes');
      await app.step('Open photo');
      await app.press(LogicalKeyboardKey.escape);
      app.sees('Pancakes');
    },
  );

  testFlow(
    'The mouse shows what can be clicked',
    looks: const [.tablet],
    prepare: (server) =>
        server.addRecipe('Pancakes', photo: true, tags: ['family']),
    (app) async {
      final mouse = await app.tester.createGesture(kind: .mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      Future<void> expectHand(Finder target) async {
        await app.finds(target);
        await mouse.moveTo(app.tester.getCenter(target.first));
        await app.tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.click,
          reason: '$target',
        );
      }

      await expectHand(find.byType(FTapOverlay));
      await app.tap('Pancakes');
      await expectHand(find.byType(FTapOverlay));
      final chips = find.byWidgetPredicate(
        (it) => it is FChip && it.onPressed != null,
      );
      await expectHand(chips);

      // They still react to clicks
      final location = app.location;
      await app.tap(chips.first);
      expect(app.location, isNot(location));
    },
  );

  testFlow(
    'Opening a draft with the keyboard',
    looks: const [.phone, .phoneGermanDark],
    prepare: (server) => server
      ..addDraft('First')
      ..addDraft('Second'),
    (app) async {
      Finder row(String label) => find.ancestor(
        of: find.text(label),
        matching: find.byType(FocusableActionDetector),
      );

      await app.openEditor();

      // One stop per row, followed by its button
      await app.focus(row('First').first);
      await app.step('First');
      await app.press(LogicalKeyboardKey.tab);
      await app.press(LogicalKeyboardKey.tab);
      expect(app.hasFocus(row('Second').first), isTrue);

      await app.press(LogicalKeyboardKey.enter);
      expect(app.location, startsWith('/recipe-editor/'));
    },
  );

  testFlow(
    'Adding tags with the button',
    prepare: (server) => server.addDraft('Pancakes'),
    (app) async {
      await app.openEditor();
      await app.tap('Pancakes');
      await app.tap(app.l10n.recipe_editor_item_page__tags);

      for (final tag in ['sweet', 'quick']) {
        await app.type(app.l10n.recipe_editor_item_tags__add_tag, tag);
        await app.tap(Symbols.add_rounded);
        app.sees('#$tag');
        // For the next tag
        expect(app.tester.testTextInput.isVisible, isTrue);
      }
      await app.step('Tags');
    },
  );

  testFlow(
    'The avatar shows when it is pressed',
    (app) async {
      final avatar = find.byType(M3EButton).first;
      final gesture = await app.tester.startGesture(
        app.tester.getCenter(avatar),
      );
      await app.tester.pump(const Duration(milliseconds: 400));
      await app.step('Pressed');
      await gesture.cancel();
    },
  );
}
