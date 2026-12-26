import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'support/flow_app.dart';
import 'support/simulated_server.dart';

void main() {
  setUpFlows();

  testFlow(
    'Importing recipes from files and websites',
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;
      await app.openImport();
      await app.step('Importers');
      await app.tap('FlavorMate Plugin');
      await app.step('Importer');
      await app.tap(l10n.btn_import);
      expect(app.server.sent('POST /v3/import-export/import'), isEmpty);

      app.files.next = ['backup.zip', 'holiday.txt', 'OLD.ZIP'];
      await app.tap(l10n.btn_file);
      app.sees(l10n.recipe_import_item_page__file_type_unsupported('.zip'));
      await app.step('Unsupported file');
      await app.finds('backup.zip');
      await app.finds('OLD.ZIP');
      expect(find.text('holiday.txt'), findsNothing);
      await app.wait(const Duration(seconds: 5));

      await app.addWebsite('no address');
      app.sees(l10n.validator__is_http_url);
      await app.step('No address');
      await app.type(
        l10n.recipe_import_item_url_dialog__label,
        'example.com/pancakes',
      );
      await app.tap(l10n.btn_add);
      await app.finds('https://example.com/pancakes');
      await app.step('Sources');

      await app.tap(app.beside('OLD.ZIP', Symbols.close_rounded));
      expect(find.text('OLD.ZIP'), findsNothing);

      await app.tap(l10n.btn_import);
      expect(app.server.drafts.map((it) => it['label']), [
        'backup.zip',
        'https://example.com/pancakes',
      ]);
      expect(app.location, '/recipe-editor');
      await app.finds('backup.zip');
      await app.step('Imported');
      await app.back();
      expect(app.location, '/more');
    },
  );

  testFlow('Importing a single recipe opens its draft', (app) async {
    final l10n = app.l10n;
    await app.openImport();
    await app.tap('FlavorMate Plugin');
    app.files.next = ['backup.zip'];
    await app.tap(l10n.btn_file);
    await app.tap(l10n.btn_import);

    app.sees(l10n.recipe_import_item_page__import_success);
    expect(
      app.location,
      '/recipe-editor/${app.server.drafts.single['id']}',
    );
    await app.back();
    expect(app.location, '/more');
  });

  testFlow(
    'Importing recipes fails',
    prepare: (server) {
      for (final (status, code) in const [
        (400, 'NO_RECIPES_FOUND'),
        (404, 'DOWNLOAD_FAILED'),
        (400, 'FILE_VERSION_UNSUPPORTED'),
        (500, 'INTERNAL_ERROR'),
      ]) {
        server.failNext(
          'POST /v3/import-export/import/{pluginId}',
          answer: SimulatedServer.error(status, code),
        );
      }
    },
    (app) async {
      final l10n = app.l10n;
      await app.openImport();
      await app.tap('Websites');
      app.seesNot(l10n.btn_file);
      await app.addWebsite('https://example.com');
      for (final message in [
        l10n.recipe_import_item_page__no_recipes_found,
        l10n.recipe_import_item_page__download_failed,
        l10n.recipe_import_item_page__file_version_unsupported,
        l10n.recipe_import_item_page__import_failure,
      ]) {
        await app.tap(l10n.btn_import);
        app.sees(message);
        app.sees('https://example.com');
        await app.step('Failed');
        await app.wait(const Duration(seconds: 5));
      }

      app.server.online = false;
      await app.tap(l10n.btn_import);
      app.sees(l10n.common__no_connection);
      app.server.online = true;
      await app.wait(const Duration(seconds: 5));

      await app.tap(l10n.btn_import);
      expect(app.server.drafts, hasLength(1));
    },
  );

  testFlow(
    'Exporting recipes',
    looks: Look.values,
    prepare: _addRecipes,
    (app) async {
      final l10n = app.l10n;
      await app.openExport();
      await app.step('Exporters');
      app.seesNot('Websites');
      await app.tap('FlavorMate Plugin');
      await app.finds('Recipe 01');
      await app.step('Recipes');
      await app.tap('Recipe 01');
      await app.tap('Recipe 02');
      await app.tap('Recipe 01');
      app.sees('${l10n.btn_download} (1)');
      await app.step('Selected');

      await app.tap('${l10n.btn_download} (1)');
      expect(app.savedFiles.content, {'export.zip': 'Recipe 02'});
      app.sees(l10n.recipe_export_item_page__export_success);
      expect(app.location, '/more');
      await app.step('Exported');
    },
  );

  testFlow('Exporting all recipes', prepare: _addRecipes, (app) async {
    final l10n = app.l10n;
    await app.openExport();
    await app.tap('FlavorMate Plugin');
    await app.tap(l10n.btn_add_all);
    app.sees('${l10n.btn_download} (30)');
    await app.tap(l10n.btn_remove_all);
    app.sees('${l10n.btn_download} (0)');
    await app.tap(l10n.btn_add_all);

    // The recipes stay selected if the file isn't saved
    app.savedFiles.cancels = true;
    await app.tap('${l10n.btn_download} (30)');
    expect(app.savedFiles.content, isEmpty);
    app.sees('${l10n.btn_download} (30)');

    app.savedFiles.cancels = false;
    await app.tap('${l10n.btn_download} (30)');
    expect(app.savedFiles.content['export.zip']!.split('\n'), hasLength(30));
  });

  testFlow(
    'Adding all recipes without a connection',
    prepare: _addRecipes,
    (app) async {
      await app.openExport();
      await app.tap('FlavorMate Plugin');
      app.server.online = false;
      await app.tap(app.l10n.btn_add_all);
      app.sees(app.l10n.recipe_export_item_page__recipes_on_error);
      await app.step('Failed');

      app.server.online = true;
      await app.tap(app.l10n.btn_add_all);
      app.sees('${app.l10n.btn_download} (30)');
    },
  );

  testFlow(
    'Exporting recipes without a connection',
    prepare: _addRecipes,
    (app) async {
      final l10n = app.l10n;
      await app.openExport();
      await app.tap('FlavorMate Plugin');
      await app.tap('Recipe 01');
      app.server.online = false;
      await app.tap('${l10n.btn_download} (1)');
      app.sees(l10n.recipe_export_item_page__export_failure);
      app.sees('${l10n.btn_download} (1)');
      await app.step('Failed');
    },
  );

  testFlow('Exporting without any recipes', (app) async {
    await app.openExport();
    await app.tap('FlavorMate Plugin');
    app.sees(app.l10n.recipe_export_item_page__recipes_on_empty);
    await app.step('No recipes');
  });

  for (final isImport in const [true, false]) {
    testFlow(
      isImport ? 'A server without importers' : 'A server without exporters',
      prepare: (server) => server.plugins.clear(),
      (app) async {
        final l10n = app.l10n;
        await (isImport ? app.openImport() : app.openExport());
        await app.step('Nothing');
        app.sees(
          isImport
              ? l10n.recipe_import_page__on_empty
              : l10n.recipe_export_page__on_empty,
        );
      },
    );
  }

  testFlow(
    'An account that may not import or export',
    prepare: (server) => server.accounts.single['roles'] = ['User'],
    (app) async {
      final l10n = app.l10n;
      await app.openMore();
      app
        ..seesNot(l10n.more_page__import_export__import_title)
        ..seesNot(l10n.more_page__import_export__export_title);
      await app.step('More');
    },
  );
}

void _addRecipes(SimulatedServer server) {
  for (var i = 1; i <= 30; i++) {
    server.addRecipe('Recipe ${'$i'.padLeft(2, '0')}');
  }
}

extension on FlowApp {
  Future<void> openMore() => tap(l10n.main_layout__more);

  Future<void> openImport() async {
    await openMore();
    await tap(l10n.more_page__import_export__import_title);
  }

  Future<void> openExport() async {
    await openMore();
    await tap(l10n.more_page__import_export__export_title);
  }

  Future<void> addWebsite(String address) async {
    await tap(l10n.btn_web);
    await type(l10n.recipe_import_item_url_dialog__label, address);
    await tap(l10n.btn_add);
  }
}
