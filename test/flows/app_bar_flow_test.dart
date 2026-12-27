import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';

const _long = 'Pancakes with blueberries, maple syrup and vanilla ice cream';

void main() {
  setUpFlows();

  testFlow(
    'The app bar changes its color while the page is scrolled',
    looks: const [Look.phone, Look.phoneGermanDark, Look.tablet],
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      await app.tap('Pancakes');
      final scheme = Theme.of(app.tester.element(_bar)).colorScheme;
      expect(_color(app), scheme.surface);

      await app.drag(
        find.byKey(const ValueKey('page-scrollable')),
        const Offset(0, -300),
      );
      expect(_color(app), scheme.surfaceContainer);
      await app.step('Scrolled');

      await app.tap(_title('Pancakes'));
      expect(_color(app), scheme.surface);
      await app.step('At the top');
    },
  );

  testFlow(
    'The app bar of a list that becomes empty',
    prepare: (server) {
      for (var i = 0; i < 15; i++) {
        server.addRecipe('Recipe $i', photo: true);
      }
    },
    (app) async {
      await app.tap(app.l10n.home_quick_actions__all_recipes);
      expect(app.location, '/recipes');
      final scheme = Theme.of(app.tester.element(_bar)).colorScheme;
      expect(_color(app), scheme.surface);
      await app.drag(
        find.byType(Scrollable).last,
        const Offset(0, -400),
      );
      expect(_color(app), scheme.surfaceContainer);
      await app.step('Scrolled');

      app.server.recipes.clear();
      await app.sendLiveUpdate(.NewRecipes);
      app.seesNot('Recipe 1');
      expect(_color(app), scheme.surface);
      await app.step('Empty');
    },
  );

  testFlow(
    'Titles of any length',
    looks: const [Look.phone, Look.phoneGermanDark, Look.smallPhoneLargeText],
    prepare: (server) => server
      ..addRecipe('Pie')
      ..addRecipe(_long),
    (app) async {
      await app.tap('Pie');
      // In the middle of the page, although there are more buttons at the end
      final width = app.tester.getSize(_bar).width;
      expect(
        app.tester.getCenter(_title('Pie')).dx,
        moreOrLessEquals(width / 2, epsilon: 1),
      );
      await app.step('Short');
      await app.back();

      await app.tap(_long);
      final title = app.tester.getRect(_title(_long));
      final bar = app.tester.getRect(_bar);
      final buttons = find.descendant(
        of: _bar,
        matching: find.byType(M3EIconButton),
      );
      // On two lines
      expect(title.height, greaterThan(40));
      expect(title.top, greaterThanOrEqualTo(bar.top));
      expect(title.bottom, lessThanOrEqualTo(bar.bottom));
      expect(
        title.left,
        greaterThanOrEqualTo(app.tester.getRect(buttons.first).right),
      );
      expect(
        title.right,
        lessThanOrEqualTo(app.tester.getRect(buttons.at(1)).left),
      );
      await app.step('Long');
    },
  );

  testFlow(
    'The app bar below the status bar',
    looks: const [Look.phone, Look.smallPhoneLargeText],
    prepare: (server) => server.addRecipe(_long),
    (app) async {
      final padding = FakeViewPadding(
        top: 50 * app.tester.view.devicePixelRatio,
      );
      app.tester.view
        ..padding = padding
        ..viewPadding = padding;
      await app.settle();
      await app.tap(_long);

      final bar = app.tester.getRect(_bar);
      expect(bar.top, 0);
      expect(bar.height, 114);
      final title = app.tester.getRect(_title(_long));
      expect(title.top, greaterThanOrEqualTo(50));
      expect(title.center.dy, moreOrLessEquals(82, epsilon: 1));
      await app.step('Status bar');
    },
  );

  testFlow(
    'The app bar next to a camera',
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      const insets = FakeViewPadding(left: 50, top: 30);
      final ratio = app.tester.view.devicePixelRatio;
      final scaled = FakeViewPadding(
        left: insets.left * ratio,
        top: insets.top * ratio,
      );
      app.tester.view
        ..physicalSize = const Size(844, 390) * ratio
        ..padding = scaled
        ..viewPadding = scaled;
      await app.settle();
      await app.tap('Pancakes');

      final back = app.tester.getRect(find.byType(BackButtonIcon));
      expect(back.left, greaterThan(50));
      expect(back.top, greaterThan(30));
      final bar = app.tester.getRect(_bar);
      expect(bar.topLeft, Offset.zero);
      expect(bar.height, 94);
      expect(
        app.tester.getCenter(_title('Pancakes')).dy,
        moreOrLessEquals(62, epsilon: 1),
      );
      await app.finds('1.');
      await app.step('Landscape');
    },
  );

  testFlow(
    'The status bar and the name of the page',
    looks: const [Look.phone, Look.phoneGermanDark],
    prepare: (server) => server.addRecipe('Pancakes'),
    (app) async {
      await app.tap('Pancakes');
      final style = app.tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find
                .descendant(
                  of: _bar,
                  matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
                )
                .first,
          )
          .value;
      expect(
        style.statusBarIconBrightness,
        app.look.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      );

      final semantics = app.tester.getSemantics(_title('Pancakes'));
      expect(
        semantics,
        isSemantics(
          isHeader: true,
          namesRoute: defaultTargetPlatform == TargetPlatform.android,
        ),
      );
    },
  );
}

final _bar = find.byType(FAppBar);

Finder _title(String title) =>
    find.descendant(of: _bar, matching: find.text(title));

Color? _color(FlowApp app) => app.tester
    .widget<Material>(
      find.descendant(of: _bar, matching: find.byType(Material)).first,
    )
    .color;
