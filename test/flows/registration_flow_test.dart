import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/simulated_server.dart';

void main() {
  setUpFlows();

  testFlow(
    'Registering and logging in',
    startAt: StartAt.serverChosen,
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.auth_page__register);
      await app.step('Empty');

      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.validator__is_empty);
      await app.step('Nothing entered');

      await app.enterRegistration();
      await app.step('Filled in');
      await app.tap(app.button(l10n.btn_register));
      expect(app.server.mails, [('ben@example.com', 'verify')]);
      app.sees(l10n.auth_register_page__success);
      app.sees(l10n.auth_page__hint);
      await app.step('Registered');
      await app.wait(const Duration(seconds: 5));

      // The link in the mail and an administrator
      app.server.accounts.last
        ..['verified'] = true
        ..['enabled'] = true;
      await app.type(l10n.login_username_text_field__label, 'ben');
      await app.tap(l10n.btn_continue);
      await app.type(l10n.login_password_text_field__label, _password);
      await app.tap(app.button(l10n.btn_login));
      expect(app.location, '/home');
    },
  );

  testFlow(
    'Registering with invalid values',
    startAt: StartAt.serverChosen,
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.auth_page__register);

      await app.enterRegistration(email: 'ben', password: 'password');
      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.validator__is_email);
      app.sees(l10n.validator__is_secure);
      await app.step('Invalid');

      // Everything the message asks for
      await app.enterRegistration(password: 'Aa1!');
      await app.tap(app.button(l10n.btn_register));
      await app.step('Password with 4 characters');

      expect(app.server.sent('POST /v3/registration'), isEmpty);
    },
  );

  testFlow(
    'Showing the password',
    startAt: StartAt.serverChosen,
    (app) async {
      final l10n = app.l10n;
      bool isHidden() => app.tester
          .widget<EditableText>(
            find.descendant(
              of: app.field(l10n.auth_register_page__password),
              matching: find.byType(EditableText),
            ),
          )
          .obscureText;

      await app.tap(l10n.auth_page__register);
      await app.enterRegistration();
      expect(isHidden(), true);

      await app.tap(Symbols.visibility_rounded);
      expect(isHidden(), false);
      app.sees(_password);
      await app.step('Password shown');

      await app.tap(Symbols.visibility_off_rounded);
      expect(isHidden(), true);
    },
  );

  testFlow(
    'The username is taken',
    startAt: StartAt.serverChosen,
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.auth_page__register);
      await app.enterRegistration(username: SimulatedServer.username);
      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.auth_register_page__account_exists);
      app.sees('Ben Example');
      await app.step('Username taken');
      await app.wait(const Duration(seconds: 5));

      await app.type(l10n.auth_register_page__username, 'ben');
      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.auth_register_page__success);
      expect(app.server.accounts, hasLength(2));
    },
  );

  testFlow(
    'An error message disappears after the next, successful registration',
    startAt: StartAt.serverChosen,
    prepare: (server) => server.failNext('POST /v3/registration'),
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.auth_page__register);
      await app.enterRegistration();
      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.common__no_connection);
      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.auth_register_page__success);
      app.seesNot(l10n.common__no_connection);
    },
  );

  testFlow(
    'The requirements for the password are readable',
    startAt: StartAt.serverChosen,
    (app) async {
      await app.tap(app.l10n.auth_page__register);
      await app.enterRegistration(password: 'password');
      await app.tap(app.button(app.l10n.btn_register));
      expect(
        app.tester
            .renderObject<RenderParagraph>(
              find.text(app.l10n.validator__is_secure),
            )
            .didExceedMaxLines,
        isFalse,
      );
    },
  );

  testFlow(
    'The connection is lost while registering',
    startAt: StartAt.serverChosen,
    (app) async {
      final l10n = app.l10n;
      await app.tap(l10n.auth_page__register);
      await app.enterRegistration();
      app.server.online = false;
      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.common__no_connection);
      app.sees('Ben Example');
      await app.step('No connection');

      app.server.online = true;
      await app.wait(const Duration(seconds: 5));
      await app.tap(app.button(l10n.btn_register));
      app.sees(l10n.auth_register_page__success);
    },
  );

  for (final (name, email, password) in const [
    ('password with a question mark', 'ben@example.com', 'Password1?'),
    ('space after the address', 'ben@example.com ', _password),
    ('mail server in the local network', 'ben@homeserver', _password),
  ]) {
    testFlow(
      'Registering with a $name',
      startAt: StartAt.serverChosen,
      (app) async {
        await app.tap(app.l10n.auth_page__register);
        await app.enterRegistration(email: email, password: password);
        await app.tap(app.button(app.l10n.btn_register));
        await app.step('Registered');
        expect(app.server.mails, hasLength(1));
      },
    );
  }

  testFlow(
    'The server allows neither registration nor recovery',
    startAt: StartAt.serverChosen,
    prepare: (server) =>
        server.features.removeAll(const ['Registration', 'Recovery']),
    (app) async {
      app.seesNot(app.l10n.auth_page__register);
      await app.step('Username');
      await _openLogin(app);
      app.seesNot(app.l10n.auth_login_page__forgot_password);
      await app.step('Password');
    },
  );

  testFlow(
    'Recovering the password',
    startAt: StartAt.serverChosen,
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;
      await _openLogin(app);
      await app.tap(l10n.auth_login_page__forgot_password);
      await app.step('Empty');

      await app.type(l10n.auth_recovery_page__email, 'anna');
      await app.tap(app.button(l10n.btn_continue));
      app.sees(l10n.validator__is_email);
      await app.step('Not an address');

      await app.type(l10n.auth_recovery_page__email, 'anna@example.com');
      await app.tap(app.button(l10n.btn_continue));
      expect(app.server.mails, [('anna@example.com', 'recovery')]);
      app.sees(l10n.auth_recovery_page__recovery_success);
      await app.step('Mail sent');
    },
  );

  testFlow(
    'Recovering the password fails, then works',
    startAt: StartAt.serverChosen,
    prepare: (server) => server.failNext('PUT /v3/recovery/password/reset'),
    (app) async {
      final l10n = app.l10n;
      await _openLogin(app);
      await app.tap(l10n.auth_login_page__forgot_password);
      await app.type(l10n.auth_recovery_page__email, 'nobody@example.com');
      await app.tap(app.button(l10n.btn_continue));
      app.sees(l10n.auth_recovery_page__recovery_failure);
      app.sees('nobody@example.com');
      await app.step('Failed');
      await app.wait(const Duration(seconds: 5));

      await app.tap(app.button(l10n.btn_continue));
      app.sees(l10n.auth_recovery_page__recovery_success);
      expect(app.server.mails, isEmpty);
    },
  );
}

const _password = 'Correct-Horse-2';

extension on FlowApp {
  Future<void> enterRegistration({
    String username = 'ben',
    String email = 'ben@example.com',
    String password = _password,
  }) async {
    await type(l10n.auth_register_page__display_name, 'Ben Example');
    await type(l10n.auth_register_page__username, username);
    await type(l10n.auth_register_page__email, email);
    await type(l10n.auth_register_page__password, password);
  }
}

Future<void> _openLogin(FlowApp app) async {
  await app.type(app.l10n.login_username_text_field__label, 'anna');
  await app.tap(app.l10n.btn_continue);
}
