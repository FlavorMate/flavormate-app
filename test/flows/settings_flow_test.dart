import 'package:flavormate/core/navigation/p_go_router.dart';
import 'package:flavormate/presentation/common/widgets/f_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/simulated_server.dart';

void main() {
  setUpFlows();

  testFlow('Shapes stand still if the device reduces motion', (app) async {
    final l10n = app.l10n;
    final shape = find.descendant(
      of: find.byType(FBadge),
      matching: find.byType(RotationTransition),
    );
    double turns() =>
        app.tester.widget<RotationTransition>(shape.first).turns.value;

    await app.openAccountSettings();
    await app.tap(l10n.settings_account_page__change_password);

    var before = turns();
    await app.tester.pump(const Duration(seconds: 1));
    expect(turns(), isNot(before));

    // Also while the page is open
    app.tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await app.settle();
    before = turns();
    await app.tester.pump(const Duration(seconds: 1));
    expect(turns(), before);
  });

  testFlow(
    'Changing the password',
    looks: Look.values,
    prepare: (server) => server.addSession('Old phone'),
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.step('Account');
      await app.tap(l10n.settings_account_page__change_password);
      await app.step('Password');

      await app.tap(Symbols.save_rounded);
      app.sees(l10n.validator__is_empty);
      await app.enterPasswords(SimulatedServer.password, 'Better-Horse-2');
      app.seesNot(Symbols.circle_rounded);
      await app.step('Entered');
      await app.tap(Symbols.save_rounded);
      app.sees(l10n.settings_account_page__change_password_success);
      expect(app.server.passwords['anna'], 'Better-Horse-2');
      expect(app.server.sessions, hasLength(1));
      app.seesNot(Symbols.check_circle_rounded);
      await app.step('Changed');

      // This device stays logged in
      app.server.expireTokens();
      await app.back();
      await app.tap(l10n.settings_account_page__sessions);
      app.sees('This device');
    },
  );

  testFlow('The current password is wrong', (app) async {
    final l10n = app.l10n;
    await app.openAccountSettings();
    await app.tap(l10n.settings_account_page__change_password);
    await app.enterPasswords('wrong', 'Better-Horse-2');
    await app.tap(Symbols.save_rounded);
    app.sees(l10n.common__password_wrong);
    expect(app.server.passwords['anna'], SimulatedServer.password);
    await app.step('Wrong password');
    await app.wait(const Duration(seconds: 5));

    await app.type(
      l10n.settings_account_password_page__old_password,
      SimulatedServer.password,
    );
    await app.tap(Symbols.save_rounded);
    app.sees(l10n.settings_account_page__change_password_success);
  });

  testFlow(
    'A password that meets all requirements',
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__change_password);
      await app.enterPasswords(SimulatedServer.password, 'Password1?');
      app.seesNot(Symbols.circle_rounded);
      await app.tap(Symbols.save_rounded);
      await app.step('Saved');
      expect(app.server.passwords['anna'], 'Password1?');
    },
  );

  testFlow(
    'Changing the email address',
    prepare: (server) =>
        server.addAccount('ben', 'Ben Example', 'Correct-Horse-2'),
    (app) async {
      final l10n = app.l10n;
      final account = app.server.accounts.first;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__change_email);

      await app.enterEmail('anna.new@example.com', repeated: 'other');
      await app.tap(Symbols.save_rounded);
      app.sees(l10n.validator__is_equal);
      await app.step('Not equal');

      await app.enterEmail('ben@example.com');
      await app.tap(Symbols.save_rounded);
      app.sees(l10n.settings_account_email_page__email_taken);
      expect(account['email'], 'anna@example.com');
      await app.step('Address taken');
      await app.wait(const Duration(seconds: 5));

      await app.enterEmail('anna.new@example.com');
      await app.tap(Symbols.save_rounded);
      app.sees(l10n.settings_account_email_page__change_email_success);
      expect(account['email'], 'anna.new@example.com');
      await app.step('Changed');
      expect(find.text('anna.new@example.com'), findsOneWidget);
      await app.back();
      app.sees('anna.new@example.com');
    },
  );

  testFlow(
    'Changing the display name',
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;
      final account = app.server.accounts.single;
      final label = l10n.settings_account_display_name_page__display_name;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__change_display_name);
      app.sees('Anna Example');
      await app.step('Display name');

      await app.type(label, ' ');
      await app.tap(Symbols.save_rounded);
      app.sees(l10n.validator__is_empty);
      expect(account['displayName'], 'Anna Example');

      app.server.failNext('PUT /v3/accounts/{id}');
      await app.type(label, ' Anna Baker ');
      await app.tap(Symbols.save_rounded);
      app.sees(l10n.common__save_on_error);
      expect(account['displayName'], 'Anna Example');
      await app.wait(const Duration(seconds: 5));

      await app.tap(Symbols.save_rounded);
      app.sees(l10n.settings_account_display_name_page__success);
      expect(account['displayName'], 'Anna Baker');
      await app.step('Changed');
      // The page closes by itself
      app
        ..seesNot(label)
        ..sees('Anna Baker');
    },
  );

  testFlow(
    'Changing the diet',
    prepare: (server) => server
      ..addRecipe('Steak', photo: true)['diet'] = 'Meat'
      ..addRecipe('Salad', photo: true)['diet'] = 'Vegan',
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.home_quick_actions__cooking);
      app.sees('Steak');
      await app.back();

      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__change_diet);
      await app.step('Diet');
      await app.tap(l10n.diet__vegan);
      app.sees(l10n.settings_account_page__change_diet_success);
      expect(app.server.accounts.single['diet'], 'Vegan');
      await app.step('Vegan');
      await app.back();
      await app.back();

      await app.tap(l10n.home_quick_actions__cooking);
      app
        ..sees('Salad')
        ..seesNot('Steak');
    },
  );

  testFlow(
    'Ending other sessions',
    looks: const [Look.phone, Look.smallPhoneLargeText],
    prepare: (server) => server
      ..addSession('Old phone')
      ..addSession('Tablet')
      ..addSession('Kitchen'),
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__sessions);
      await app.finds('Old phone');
      // The session of this device is marked and can't be deleted
      await app.finds(
        find.textContaining(l10n.settings_account_sessions_page__current),
      );
      expect(find.byIcon(Symbols.delete_rounded), findsNWidgets(3));
      await app.step('Sessions');

      await app.tap('Old phone');
      await app.step('Details');
      await app.tap(l10n.btn_close);

      await app.tap(app.beside('Old phone', Symbols.delete_rounded));
      await app.step('End the session?');
      await app.tap(l10n.btn_yes);
      app.sees(l10n.settings_account_sessions_page__delete_success);
      app.seesNot('Old phone');
      expect(app.server.sessions, hasLength(3));
      await app.wait(const Duration(seconds: 5));

      await app.tap(Symbols.logout_rounded);
      await app.tap(l10n.btn_yes);
      app.sees(l10n.settings_account_sessions_page__delete_all_success);
      expect(app.server.sessions, hasLength(1));
      await app.finds('This device');
      await app.step('Only this device');
    },
  );

  testFlow(
    'Ending a session fails',
    prepare: (server) => server
      ..addSession('Old phone')
      ..failNext('DELETE /v3/auth/sessions'),
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__sessions);
      await app.tap(Symbols.logout_rounded);
      await app.tap(l10n.btn_yes);
      app.sees(l10n.settings_account_sessions_page__delete_all_failure);
      app.sees('Old phone');
      await app.step('Failed');
    },
  );

  testFlow(
    'Deleting an external connection',
    prepare: (server) => server
      ..addOidcLink('Example Login', 'anna@login.example.com')
      ..addOidcLink('Family Login', 'anna@family.example.com'),
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__oidc_links);
      await app.step('Connections');
      await app.tap('Example Login');
      await app.step('Details');
      await app.tap(l10n.btn_close);

      await app.tap(app.beside('Example Login', Symbols.delete_rounded));
      await app.step('Delete the connection?');
      await app.tap(l10n.btn_yes);
      app
        ..seesNot('Example Login')
        ..sees('Family Login');
      expect(app.server.oidcLinks, hasLength(1));
      await app.wait(const Duration(seconds: 5));

      await app.tap(Symbols.delete_rounded);
      await app.tap(l10n.btn_yes);
      app.sees(l10n.settings_account_oidc_link_page__on_empty);
    },
  );

  testFlow('Changing and deleting the avatar', (app) async {
    final l10n = app.l10n;
    final account = app.server.accounts.single;
    await app.openAccountDialog();
    app.preparePhoto();
    await app.tap(Symbols.camera_alt_rounded);
    await app.step('Avatar');
    await app.tap(l10n.avatar_dialog__change);
    app.sees(l10n.avatar_utils__change_avatar_success);
    expect(account['avatar'], isNotNull);
    await app.step('Changed');
    await app.wait(const Duration(seconds: 5));

    await app.tap(Symbols.camera_alt_rounded);
    await app.tap(l10n.avatar_dialog__delete);
    expect(account['avatar'], isNull);
    await app.step('Deleted');
  });

  testFlow(
    'Deleting the avatar fails',
    (app) async {
      final l10n = app.l10n;
      await app.openAccountDialog();
      app.preparePhoto();
      await app.tap(Symbols.camera_alt_rounded);
      await app.tap(l10n.avatar_dialog__change);
      await app.wait(const Duration(seconds: 5));
      await app.tap(Symbols.camera_alt_rounded);
      app.server.online = false;
      await app.tap(l10n.avatar_dialog__delete);
      app.sees(l10n.avatar_utils__change_avatar_failure);
      await app.step('Failed');

      // The account is still shown
      app.server.online = true;
      await app.tap(Symbols.camera_alt_rounded);
      await app.tap(l10n.avatar_dialog__delete);
      app.sees(l10n.avatar_utils__change_avatar_success);
      expect(app.server.accounts.single['avatar'], isNull);
    },
  );

  testFlow('Changing the diet without a connection', (app) async {
    final l10n = app.l10n;
    await app.openAccountSettings();
    await app.tap(l10n.settings_account_page__change_diet);
    app.server.online = false;
    await app.tap(l10n.diet__vegan);
    app.sees(l10n.settings_account_page__change_diet_failure);
    app.sees(l10n.diet__vegan);
    await app.step('Failed');

    app.server.online = true;
    await app.tap(l10n.diet__vegan);
    app.sees(l10n.settings_account_page__change_diet_success);
  });

  testFlow(
    'Changing the theme',
    looks: const [Look.phone, Look.phoneGermanDark],
    (app) async {
      final l10n = app.l10n;
      Color primary() => Theme.of(
        app.tester.element(find.text(l10n.settings_app_page__theme_title)),
      ).colorScheme.primary;

      await app.openAppSettings();
      final before = primary();
      await app.step('Settings');
      await app.tap(l10n.settings_app_page__theme_title);
      await app.step('Theme');
      await app.tap(l10n.color__default__blue);
      await app.step('Blue');
      await app.tap(Symbols.save_rounded);
      await app.wait();
      expect(app.location, isNot(endsWith('/theme')));
      final blue = primary();
      expect(blue, isNot(before));
      await app.step('Saved');

      await app.open();
      await app.openAppSettings();
      expect(primary(), blue, reason: 'The theme is remembered');
    },
  );

  testFlow(
    'Changing how images are shown',
    prepare: (server) => server.addRecipe('Pancakes', photo: true),
    (app) async {
      final l10n = app.l10n;
      await app.openAppSettings();
      await app.tap(l10n.settings_app_page__image_mode_title);
      await app.step('Image mode');
      await app.tap(l10n.settings_app_image_mode_page__fit_mode);
      await app.step('Fit');
      await app.back();
      await app.back();
      await app.tap('Pancakes');
      await app.step('Recipe');
    },
  );

  testFlow(
    'The session ends while a page is open',
    prepare: (server) => server.addSession('Old phone'),
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      app.server.endAllSessions();
      await app.tap(l10n.settings_account_page__sessions);
      await app.wait(const Duration(seconds: 2));
      expect(app.location, '/server');
      app.sees(l10n.common__session_ended);
      // No page of the account is left behind this one
      expect(navigationKey.currentState!.canPop(), false);
      await app.step('Logged out');
    },
  );

  testFlow(
    'Deleting the own account',
    looks: Look.values,
    prepare: (server) => server
      ..addAccount('ben', 'Ben Example', 'Correct-Horse-2')
      ..accounts.last['roles'] = ['User', 'Admin']
      ..addRecipe('Pancakes')
      ..addSession('Old phone'),
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__delete);
      await app.step('Page');
      await app.tap(l10n.settings_account_delete_page__submit);
      app.sees(l10n.validator__is_empty);

      await app.type(l10n.settings_account_delete_page__password, 'wrong');
      await app.tap(l10n.settings_account_delete_page__submit);
      app.sees(l10n.common__password_wrong);
      expect(app.server.accounts, hasLength(2));
      await app.step('Wrong password');

      await app.type(
        l10n.settings_account_delete_page__password,
        SimulatedServer.password,
      );
      app.seesNot(l10n.common__password_wrong);
      await app.tap(l10n.settings_account_delete_page__submit);
      expect(app.server.accounts.single['username'], 'ben');
      expect(app.server.recipes, isEmpty);
      expect(app.server.sessions, isEmpty);
      expect(app.location, '/server');
      app.sees(l10n.settings_account_delete_page__success);
      await app.step('Deleted');
      // No page of the deleted account is left behind this one
      expect(find.byType(BackButtonIcon), findsNothing);
      expect(navigationKey.currentState!.canPop(), false);

      await app.open();
      expect(app.location, '/server');
    },
  );

  testFlow(
    'The last admin deletes the own account',
    prepare: (server) => server.accounts.single['roles'] = ['User', 'Admin'],
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__delete);
      await app.type(
        l10n.settings_account_delete_page__password,
        SimulatedServer.password,
      );
      await app.tap(l10n.settings_account_delete_page__submit);
      app.sees(l10n.settings_account_delete_page__last_admin);
      expect(app.server.accounts, hasLength(1));
      await app.step('Last admin');
    },
  );

  testFlow(
    'Deleting the own account fails, then works',
    prepare: (server) => server
      ..accounts.single['roles'] = ['User']
      ..failNext(
        'POST /v3/accounts/self/delete',
        answer: SimulatedServer.error(500, 'INTERNAL_ERROR'),
      ),
    (app) async {
      final l10n = app.l10n;
      await app.openAccountSettings();
      await app.tap(l10n.settings_account_page__delete);
      // This account may not export
      app.seesNot(l10n.settings_account_delete_page__export);
      await app.type(
        l10n.settings_account_delete_page__password,
        SimulatedServer.password,
      );
      await app.tap(l10n.settings_account_delete_page__submit);
      app.sees(l10n.settings_account_delete_page__failure);

      app.server.online = false;
      await app.tap(l10n.settings_account_delete_page__submit);
      app.sees(l10n.common__no_connection);
      await app.step('No connection');
      expect(app.server.accounts, hasLength(1));

      app.server.online = true;
      await app.tap(l10n.settings_account_delete_page__submit);
      expect(app.server.accounts, isEmpty);
      expect(app.location, '/server');
    },
  );

  testFlow('Exporting recipes before deleting the account', (app) async {
    final l10n = app.l10n;
    await app.openAccountSettings();
    await app.tap(l10n.settings_account_page__delete);
    await app.tap(l10n.settings_account_delete_page__export);
    expect(app.location, '/recipe-export');
    await app.back();
    app.sees(l10n.settings_account_delete_page__submit);
  });

  testFlow('The account without a connection', (app) async {
    await app.openAccountDialog();
    await app.step('Account');
    app.server.online = false;
    await app.tap(app.l10n.btn_logout);
    await app.wait(const Duration(seconds: 2));
    await app.step('Logged out');
    expect(app.location, '/server');
  });
}

extension on FlowApp {
  Future<void> openAccountDialog() => tap(find.text('A').last);

  Future<void> openAccountSettings() async {
    await openAccountDialog();
    await tap(l10n.home_account_dialog_account_section__manage_account);
  }

  Future<void> openAppSettings() async {
    await openAccountDialog();
    await tap(l10n.home_account_dialog_settings_section__title);
  }

  Future<void> enterPasswords(String current, String next) async {
    await type(l10n.settings_account_password_page__old_password, current);
    await type(l10n.settings_account_password_page__new_password_1, next);
    await type(l10n.settings_account_password_page__new_password_2, next);
  }

  Future<void> enterEmail(String address, {String? repeated}) async {
    await type(l10n.settings_account_email_page__new_email_1, address);
    await type(
      l10n.settings_account_email_page__new_email_2,
      repeated ?? address,
    );
    await type(
      l10n.settings_account_email_page__password,
      SimulatedServer.password,
    );
  }
}
