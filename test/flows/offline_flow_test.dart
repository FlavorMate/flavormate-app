import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/recipe_steps.dart';

/// If a change can't be saved without a connection, the page has to stay usable
/// instead of turning into an error.
void main() {
  setUpFlows();

  testFlow(
    'Ending a session without a connection',
    prepare: (server) => server.addSession('Old phone'),
    (app) async {
      final l10n = app.l10n;
      await app.tap(find.text('A').last);
      await app.tap(l10n.home_account_dialog_account_section__manage_account);
      await app.tap(l10n.settings_account_page__sessions);
      app.server.online = false;
      await app.tap(app.beside('Old phone', Symbols.delete_rounded));
      await app.tap(l10n.btn_yes);
      app
        ..sees(l10n.settings_account_sessions_page__delete_failure)
        ..sees('Old phone');
      await app.step('Failed');
    },
  );

  testFlow(
    'Deleting an external connection without a connection',
    prepare: (server) => server.addOidcLink('Example Login', 'anna'),
    (app) async {
      final l10n = app.l10n;
      await app.tap(find.text('A').last);
      await app.tap(l10n.home_account_dialog_account_section__manage_account);
      await app.tap(l10n.settings_account_page__oidc_links);
      app.server.online = false;
      await app.tap(Symbols.delete_rounded);
      await app.tap(l10n.btn_yes);
      app
        ..sees(l10n.settings_account_oidc_link_page__delete_failure)
        ..sees('Example Login');
      await app.step('Failed');
    },
  );

  testFlow(
    'Managing accounts without a connection',
    prepare: (server) {
      (server.accounts.single['roles'] as List).add('Admin');
      server.addAccount('ben', 'Ben Example', 'Correct-Horse-2');
    },
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.main_layout__more);
      await app.tap(l10n.more_page__admin_account_management);
      app.server.online = false;
      await app.tap('@ben');
      await app.tap(
        l10n.administration_account_management_actions_dialog__actions_disable,
      );
      app
        ..sees(l10n.common__save_on_error)
        ..sees('@ben');
      await app.step('Failed');
    },
  );

  testFlow('Deleting a recipe draft without a connection', (app) async {
    final l10n = app.l10n;
    await app.createDraft();
    await app.enterCommon('Soup');
    await app.back();
    app.server.online = false;
    await app.tap(Symbols.delete_rounded);
    await app.tap(l10n.btn_yes);
    app.sees('Soup');
    await app.step('Failed');
    app.server.online = true;
    await app.tap(Symbols.delete_rounded);
    await app.tap(l10n.btn_yes);
    expect(app.server.drafts, isEmpty);
  });

  testFlow('Creating a story draft without a connection', (app) async {
    final l10n = app.l10n;
    await app.tap(l10n.main_layout__more);
    await app.tap(l10n.more_page__story_editor);
    app.server.online = false;
    await app.tap(find.byType(M3EFab));
    await app.step('Failed');
    app.server.online = true;
    await app.tap(find.byType(M3EFab));
    expect(app.server.storyDrafts, hasLength(1));
  });

  testFlow('Creating a book without a connection', (app) async {
    final l10n = app.l10n;
    app.server.addBook('Dinner');
    await app.tap(l10n.main_layout__library);
    app.sees('Dinner');
    app.server.online = false;
    await app.tap(find.byType(M3EFab));
    await app.tester.enterText(find.byType(EditableText).last, 'Lunch');
    await app.tap(l10n.btn_save);
    app
      ..sees(l10n.common__save_on_error)
      ..sees('Lunch');
    await app.step('Failed');

    app.server.online = true;
    await app.tap(l10n.btn_save);
    app
      ..seesNot(l10n.create_book_dialog__title)
      ..sees('Dinner')
      ..sees('Lunch');
  });
}
