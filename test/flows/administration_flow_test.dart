import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/simulated_server.dart';

void main() {
  setUpFlows();

  testFlow(
    'Creating an account',
    looks: Look.values,
    prepare: _addAccounts,
    (app) async {
      final l10n = app.l10n;
      await app.openMore();
      await app.step('More');
      await app.tap(l10n.more_page__admin_account_management);
      await app.finds('@ben');
      await app.step('Accounts');

      await app.tap(Symbols.add_rounded);
      await app.step('New account');
      await app.tap(l10n.btn_save);
      app.sees(l10n.validator__is_empty);
      await app.step('Nothing entered');
      await app.enterAccount('dora', 'Dora Example');
      await app.tap(l10n.btn_save);
      app.sees(l10n.recipes_item_page__create_success);
      expect(app.server.passwords['dora'], 'Correct-Horse-4');
      await app.finds('@dora');
      await app.step('Created');
    },
  );

  testFlow('A new account can log in', prepare: _addAccounts, (app) async {
    final l10n = app.l10n;
    await app.openAccounts();
    await app.tap(Symbols.add_rounded);
    await app.enterAccount('dora', 'Dora Example');
    await app.tap(l10n.btn_save);
    await app.back();
    await app.tap(l10n.main_layout__home);
    await app.tap(find.text('A').last);
    await app.tap(l10n.btn_logout);

    await app.logIn('dora', 'Correct-Horse-4');
    expect(app.location, '/home');
    await app.openMore();
    app.seesNot(l10n.more_page__admin_title);
  });

  testFlow(
    'The username of a new account is taken',
    prepare: _addAccounts,
    (app) async {
      final l10n = app.l10n;
      await app.openAccounts();
      await app.tap(Symbols.add_rounded);
      await app.enterAccount('ben', 'Another Ben');
      await app.tap(l10n.btn_save);
      await app.finds(
        l10n.administration_account_management_new_account_dialog__account_exists,
      );
      expect(app.server.accounts, hasLength(3));
      await app.step('Taken');

      // Everything else is still there
      app.sees('Another Ben');
      await app.type(
        l10n.administration_account_management_new_account_dialog__username,
        'ben2',
      );
      await app.type(
        l10n.administration_account_management_new_account_dialog__email,
        'ben2@example.com',
      );
      await app.tap(l10n.btn_save);
      app.sees(l10n.recipes_item_page__create_success);
      expect(app.server.accounts.last['displayName'], 'Another Ben');
    },
  );

  testFlow(
    'Disabling and enabling an account',
    looks: const [Look.phone, Look.smallPhoneLargeText],
    prepare: _addAccounts,
    (app) async {
      final l10n = app.l10n;
      final ben = app.server.accounts[1];
      await app.openAccounts();
      await app.tap('@ben');
      await app.step('Actions');
      await app.tap(
        l10n.administration_account_management_actions_dialog__actions_disable,
      );
      expect(ben['enabled'], false);
      app.sees(
        l10n.administration_account_management_page__disable_success(
          'Ben Example',
        ),
      );
      await app.step('Disabled');
      await app.wait(const Duration(seconds: 5));
      await app.tap('@ben');
      await app.tap(
        l10n.administration_account_management_actions_dialog__actions_enable,
      );
      expect(ben['enabled'], true);
      app.sees(
        l10n.administration_account_management_page__enable_success(
          'Ben Example',
        ),
      );
    },
  );

  testFlow('Disabling an account fails', prepare: _addAccounts, (app) async {
    final l10n = app.l10n;
    await app.openAccounts();
    app.server.failNext('PUT /v3/admin/account/{id}/activeState');
    await app.tap('@ben');
    await app.tap(
      l10n.administration_account_management_actions_dialog__actions_disable,
    );
    app.sees(l10n.common__save_on_error);
    await app.step('Failed');
  });

  testFlow('Setting a password', prepare: _addAccounts, (app) async {
    final l10n = app.l10n;
    await app.openAccounts();
    await app.tap('@ben');
    await app.tap(
      l10n.administration_account_management_actions_dialog__actions_set_password,
    );
    final field =
        l10n.administration_account_management_password_dialog__new_password;
    await app.type(field, 'short');
    await app.tap(l10n.btn_save);
    await app.step('Too weak');
    expect(app.server.passwords['ben'], 'Correct-Horse-2');
    await app.type(field, 'Better-Horse-2');
    await app.tap(l10n.btn_save);
    app.sees(l10n.administration_account_management_page__password_success);
    expect(app.server.passwords['ben'], 'Better-Horse-2');
    await app.step('Changed');
  });

  testFlow(
    'Changing the roles of an account',
    looks: Look.values,
    prepare: _addAccounts,
    (app) async {
      final l10n = app.l10n;
      final ben = app.server.accounts[1];
      await app.openAccounts();
      await app.openRoles('@ben');
      await app.step('Roles');
      await app.tap(l10n.administration_account_management_roles_dialog__admin);
      await app.tap(
        l10n.administration_account_management_roles_dialog__import_hint,
      );
      await app.step('Selected');
      await app.tap(l10n.btn_cancel);
      expect(ben['roles'], ['User', 'Import', 'Export']);

      // The canceled changes are gone
      await app.openRoles('@ben');
      await app.tap(l10n.administration_account_management_roles_dialog__admin);
      await app.tap(
        l10n.administration_account_management_roles_dialog__import_hint,
      );
      await app.tap(l10n.btn_save);
      app.sees(
        l10n.administration_account_management_page__roles_success(
          'Ben Example',
        ),
      );
      expect(ben['roles'], ['User', 'Export', 'Admin']);
      await app.step('Changed');

      // Nothing changed
      final sent = app.server.sent('PUT /v3/admin/account').length;
      await app.openRoles('@ben');
      await app.tap(l10n.btn_save);
      expect(app.server.sent('PUT /v3/admin/account'), hasLength(sent));
    },
  );

  testFlow(
    'Changing the own roles',
    prepare: (server) {
      _addAccounts(server);
      (server.accounts.first['roles'] as List).remove('Export');
    },
    (app) async {
      final l10n = app.l10n;
      final anna = app.server.accounts.first;
      await app.openMore();
      app.seesNot(l10n.more_page__import_export__export_description);
      await app.tap(l10n.more_page__admin_account_management);
      await app.openRoles('@anna');
      await app.step('Own roles');
      await app.tap(l10n.administration_account_management_roles_dialog__admin);
      await app.tap(
        l10n.administration_account_management_roles_dialog__export_hint,
      );
      await app.tap(l10n.btn_save);
      expect(anna['roles'], containsAll(['Admin', 'Export']));

      // Can be used at once
      await app.back();
      await app.tap(l10n.more_page__import_export__export_description);
      expect(app.location, '/recipe-export');
      app.sees('FlavorMate Plugin');
    },
  );

  testFlow('Changing the roles fails', prepare: _addAccounts, (app) async {
    final l10n = app.l10n;
    await app.openAccounts();
    app.server.failNext('DELETE /v3/admin/account/{id}/roles/{role}');
    await app.openRoles('@ben');
    await app.tap(
      l10n.administration_account_management_roles_dialog__import_hint,
    );
    await app.tap(l10n.btn_save);
    app.sees(l10n.common__save_on_error);
    expect(app.server.accounts[1]['roles'], contains('Import'));
  });

  testFlow(
    'Deleting an account',
    looks: const [Look.phone, Look.phoneGermanDark],
    prepare: (server) {
      _addAccounts(server);
      server.addRecipe('Soup', username: 'ben');
    },
    (app) async {
      final l10n = app.l10n;
      final delete =
          l10n.administration_account_management_actions_dialog__actions_delete;
      await app.openAccounts();
      await app.tap('@ben');
      await app.tap(delete);
      await app.step('Delete the account?');
      await app.tap(l10n.btn_cancel);
      expect(app.server.accounts, hasLength(3));

      await app.tap('@ben');
      await app.tap(delete);
      await app.tap(l10n.btn_yes);
      app.sees(
        l10n.administration_account_management_page__delete_account_success,
      );
      expect(app.server.accounts, hasLength(2));
      app.seesNot('@ben');
      await app.step('Deleted');
      await app.back();
      await app.tap(l10n.main_layout__home);
      app.seesNot('Soup');
    },
  );

  testFlow(
    'The own account cannot be disabled or deleted',
    prepare: _addAccounts,
    (app) async {
      final l10n = app.l10n;
      await app.openAccounts();
      await app.tap('@anna');
      await app.step('Actions');
      await app.tap(
        l10n.administration_account_management_actions_dialog__actions_delete,
      );
      app.seesNot(
        l10n.administration_account_management_page__delete_account_title,
      );
      expect(app.server.accounts, hasLength(3));

      await app.tap(
        l10n.administration_account_management_actions_dialog__actions_disable,
      );
      expect(app.server.accounts.first['enabled'], true);
      expect(app.server.sent('PUT /v3/admin/account'), isEmpty);
    },
  );

  testFlow(
    'Changing the avatar of somebody else',
    prepare: _addAccounts,
    (app) async {
      final l10n = app.l10n;
      await app.openAccounts();
      app.preparePhoto();
      await app.tap('@ben');
      await app.tap(
        l10n.administration_account_management_actions_dialog__actions_avatar_change,
      );
      await app.tap(l10n.avatar_dialog__change);
      app.sees(l10n.avatar_utils__change_avatar_success);
      expect(app.server.accounts[1]['avatar'], isNotNull);
      expect(app.server.accounts[0]['avatar'], isNull);
      await app.step('Changed');

      await app.tap('@ben');
      await app.tap(
        l10n.administration_account_management_actions_dialog__actions_avatar,
      );
      await app.step('Avatar');
      // There is only one picture
      app.sees(Symbols.close_rounded);
      app.seesNot(Symbols.arrow_forward_rounded);
    },
  );

  testFlow('Opening the page of an account', prepare: _addAccounts, (
    app,
  ) async {
    final l10n = app.l10n;
    await app.openAccounts();
    await app.tap('@ben');
    await app.tap(
      l10n.administration_account_management_actions_dialog__actions_open,
    );
    expect(app.location, startsWith('/accounts/'));
    app.sees('Ben Example');
    await app.step('Account');
    await app.back();
    app.sees('@ben');
  });

  testFlow(
    'Many accounts',
    looks: const [Look.phone, Look.tablet],
    prepare: (server) {
      _addAccounts(server);
      for (var i = 10; i < 60; i++) {
        server.addAccount('person$i', 'Person $i', 'Correct-Horse-5');
      }
    },
    (app) async {
      await app.openAccounts();
      await app.step('Start');
      await app.finds('@person59');
      await app.step('End');
    },
  );

  testFlow(
    'The accounts cannot be loaded',
    prepare: (server) {
      _addAccounts(server);
      server.failNext('GET /v3/admin/accounts');
    },
    (app) async {
      final l10n = app.l10n;
      await app.openAccounts();
      app.sees(l10n.administration_account_management_page__on_error);
      await app.step('Failed');
      await app.back();
    },
  );
}

/// Anna is an admin.
void _addAccounts(SimulatedServer server) {
  (server.accounts.single['roles'] as List).add('Admin');
  server
    ..addAccount('ben', 'Ben Example', 'Correct-Horse-2')
    ..addAccount('cleo', 'Cleo Example', 'Correct-Horse-3');
}

extension on FlowApp {
  Future<void> openMore() => tap(l10n.main_layout__more);

  Future<void> openAccounts() async {
    await openMore();
    await tap(l10n.more_page__admin_account_management);
  }

  Future<void> openRoles(String username) async {
    await tap(username);
    await tap(
      l10n.administration_account_management_actions_dialog__actions_roles,
    );
  }

  Future<void> logIn(String username, String password) async {
    await tester.enterText(find.byType(EditableText), SimulatedServer.url);
    await tap(l10n.btn_continue);
    await type(l10n.login_username_text_field__label, username);
    await tap(l10n.btn_continue);
    await type(l10n.login_password_text_field__label, password);
    await tap(button(l10n.btn_login));
  }

  Future<void> enterAccount(String username, String displayName) async {
    await type(
      l10n.administration_account_management_new_account_dialog__display_name,
      displayName,
    );
    await type(
      l10n.administration_account_management_new_account_dialog__username,
      username,
    );
    await type(
      l10n.administration_account_management_new_account_dialog__password,
      'Correct-Horse-4',
    );
    await type(
      l10n.administration_account_management_new_account_dialog__email,
      '$username@example.com',
    );
  }
}
