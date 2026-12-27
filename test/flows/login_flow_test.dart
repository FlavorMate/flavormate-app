import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'support/flow_app.dart';
import 'support/simulated_server.dart';

void main() {
  setUpFlows();

  testFlow(
    'First login',
    startAt: StartAt.firstStart,
    looks: Look.values,
    (app) async {
      final l10n = app.l10n;
      await app.step('Welcome');

      await app.tap(l10n.btn_continue);
      expect(app.location, '/server');
      await app.step('No address');

      await app.tester.enterText(
        find.byType(EditableText),
        '${SimulatedServer.url}/',
      );
      await app.tap(l10n.btn_continue);
      app.sees(SimulatedServer.url);
      await app.step('Username');

      await app.type(l10n.login_username_text_field__label, 'anna');
      await app.tap(l10n.btn_continue);
      await app.step('Password');

      // The password can be typed right away
      expect(app.tester.testTextInput.isVisible, isTrue);
      app.tester.testTextInput.enterText('wrong');
      await app.tester.pump();
      await app.tap(app.button(l10n.btn_login));
      app.sees(l10n.auth_login_page__credentials_invalid);
      app.sees('anna');
      await app.step('Wrong password');

      await app.type(
        l10n.login_password_text_field__label,
        SimulatedServer.password,
      );
      await app.tap(app.button(l10n.btn_login));
      expect(app.location, '/home');
      app.sees(l10n.main_layout__home);
      await app.step('Home');

      await app.open();
      expect(app.location, '/home', reason: 'The login is remembered');
    },
  );

  testFlow(
    'The server is unreachable before the login',
    startAt: StartAt.serverChosen,
    prepare: (server) => server.online = false,
    (app) async {
      app.sees(app.l10n.auth_page__no_connection);
      await app.step('No connection');

      app.server.online = true;
      await app.wait(const Duration(seconds: 3));
      app.sees(app.l10n.auth_page__hint);
    },
  );

  testFlow(
    'The connection is lost while logging in',
    startAt: StartAt.serverChosen,
    (app) async {
      await _openPassword(app);
      app.server.online = false;
      await app.tap(app.button(app.l10n.btn_login));
      app.sees(app.l10n.auth_login_page__no_connection);
      await app.step('No connection');

      app.server.online = true;
      await app.tap(app.button(app.l10n.btn_login));
      expect(app.location, '/home');
    },
  );

  testFlow(
    'The account is not ready yet',
    startAt: StartAt.serverChosen,
    prepare: (server) => server.accounts.single
      ..['enabled'] = false
      ..['verified'] = false,
    (app) async {
      final account = app.server.accounts.single;
      final login = app.button(app.l10n.btn_login);

      await _openPassword(app);
      await app.tap(login);
      app.sees(app.l10n.auth_login_page__account_not_enabled);
      await app.step('Not enabled');

      account['enabled'] = true;
      await app.tap(login);
      app.sees(app.l10n.auth_login_page__account_not_verified);
      app.seesNot(app.l10n.auth_login_page__account_not_enabled);

      account['verified'] = true;
      app.server.failNext(
        'POST /v3/auth/login',
        answer: SimulatedServer.error(500, 'INTERNAL_ERROR'),
      );
      await app.tap(login);
      app.sees(app.l10n.auth_login_page__login_on_error);

      await app.tap(login);
      expect(app.location, '/home');
    },
  );

  testFlow(
    'The server has another major version',
    startAt: StartAt.serverChosen,
    prepare: (server) => server.version = '6.3.3',
    (app) async {
      app.sees(app.l10n.server_outdated_page__hint_1);
      await app.step('Outdated');

      app.server.version = '7.0.0';
      await app.wait(const Duration(seconds: 6));
      app.seesNot(app.l10n.server_outdated_page__hint_1);
      app.sees(app.l10n.auth_page__hint);
    },
  );

  testFlow('The server is unreachable when the app starts', (app) async {
    app.server.online = false;
    await app.open();
    app.sees(app.l10n.splash_page__no_connection);
    await app.step('No connection');
  });

  testFlow(
    'The connection returns while the app starts',
    (app) async {
      app.server.online = false;
      await app.open();

      app.server.online = true;
      await app.wait(const Duration(seconds: 3));
      expect(app.location, '/home');
    },
  );

  testFlow(
    'The connection is lost while the app starts',
    (app) async {
      app.server.failNext('GET /v3/units');
      await app.open();
      await app.wait(const Duration(seconds: 10));
      expect(app.texts, isNotEmpty);
    },
  );

  testFlow(
    'An error message disappears after the next, successful login',
    startAt: StartAt.serverChosen,
    prepare: (server) => server.failNext('POST /v3/auth/login'),
    (app) async {
      await _openPassword(app);
      await app.tap(app.button(app.l10n.btn_login));
      app.sees(app.l10n.auth_login_page__no_connection);
      await app.tap(app.button(app.l10n.btn_login));
      expect(app.location, '/home');
      app.seesNot(app.l10n.auth_login_page__no_connection);
    },
  );

  testFlow('An expired token is renewed unnoticed', (app) async {
    app.server.expireTokens();
    await app.tap(app.l10n.main_layout__library);
    await app.wait(const Duration(seconds: 2));
    expect(app.location, '/library');
    expect(app.server.sent('POST /v3/auth/refresh'), hasLength(1));
    await app.step('Library');
  });

  testFlow('The session was ended on another device', (app) async {
    app.server.endAllSessions();
    await app.tap(app.l10n.main_layout__library);
    await app.wait(const Duration(seconds: 2));
    expect(app.location, '/server');
    app.sees(app.l10n.common__session_ended);
    await app.step('Logged out');
  });

  testFlow('Logging out', (app) async {
    await app.tap(find.text('A'));
    await app.step('Account');
    await app.tap(app.l10n.btn_logout);
    expect(app.location, '/server');
    expect(app.server.sent('POST /v3/auth/logout'), hasLength(1));
    app
      ..seesNot(Symbols.close_rounded)
      ..seesNot(app.l10n.common__session_ended);
    await app.step('Logged out');

    await app.open();
    expect(app.location, '/server');
  });
}

Future<void> _openPassword(FlowApp app) async {
  await app.type(app.l10n.login_username_text_field__label, 'anna');
  await app.tap(app.l10n.btn_continue);
  await app.type(
    app.l10n.login_password_text_field__label,
    SimulatedServer.password,
  );
}
