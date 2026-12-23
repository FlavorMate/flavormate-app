import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flavormate/core/apis/rest/p_dio_auth.dart';
import 'package:flavormate/core/apis/rest/p_dio_public.dart';
import 'package:flavormate/core/auth/providers/p_auth.dart';
import 'package:flavormate/core/config/app_links/p_app_links.dart';
import 'package:flavormate/data/datasources/extensions/oidc_controller_api.dart';
import 'package:flavormate/data/models/core/auth/auth_login_form.dart';
import 'package:flavormate/data/models/core/auth/oidc/oidc_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'p_oidc.g.dart';

@riverpod
class POIDC extends _$POIDC {
  static const _loginTimeout = Duration(minutes: 10);

  /// Completes when the user cancels the current login.
  Completer<Null>? _cancelled;

  @override
  Future<List<OIDCProvider>> build() async {
    // The browser can't return to the web app through the redirect address
    if (kIsWeb) return [];

    final dio = ref.watch(pDioPublicProvider);

    final client = OIDCControllerApi(dio);

    final response = await client.getProviders();

    return response.hasError ? [] : response.data!;
  }

  /// Opens the login in the browser and returns the access token.
  ///
  /// Returns null if the login fails, takes too long or is cancelled with
  /// [cancelRequest].
  Future<String?> requestTokens(OIDCProvider provider) {
    final cancelled = _cancelled = Completer<Null>();

    return Future.any([_requestTokens(provider, cancelled), cancelled.future]);
  }

  /// Stops waiting for the login.
  void cancelRequest() {
    final cancelled = _cancelled;
    if (cancelled != null && !cancelled.isCompleted) cancelled.complete();
  }

  Future<String?> _requestTokens(
    OIDCProvider provider,
    Completer<Null> cancelled,
  ) async {
    try {
      final scopes = ['openid', 'profile', 'email'];

      // 1. PKCE
      final codeVerifier = _generateRandomString(128);
      final codeChallenge = _generateCodeChallenge(codeVerifier);

      // 2. Discovery
      final discoveryUrl = provider.url;
      final discoveryResp = await http.get(Uri.parse(discoveryUrl));
      final discovery = jsonDecode(discoveryResp.body);
      final authEndpoint = discovery['authorization_endpoint'] as String;

      if (cancelled.isCompleted) return null;

      // 3. Listen for the redirect, then open the browser
      final loginState = _generateRandomString(32);
      final redirect = _waitForRedirect(
        provider.redirectUri,
        loginState,
        cancelled.future,
      );

      await _openAuthUrl(
        clientId: provider.clientId,
        redirectUri: provider.redirectUri,
        state: loginState,
        codeChallenge: codeChallenge,
        scopes: scopes,
        authorizationEndpoint: authEndpoint,
      );

      // 4. Wait for the redirect. There is no code if the user denied access
      final code = (await redirect)?.queryParameters['code'];
      if (code == null) return null;

      // 5. Exchange code for id token
      final dio = ref.read(pDioPublicProvider);
      final client = OIDCControllerApi(dio);

      final idToken = await client.exchangeCode(
        issuer: provider.issuer,
        clientId: provider.clientId,
        code: code,
        codeVerifier: codeVerifier,
        redirectUri: provider.redirectUri,
      );

      return idToken.data;
    } catch (e) {
      // Also stops listening for the redirect
      if (!cancelled.isCompleted) cancelled.complete();
      return null;
    }
  }

  Future<Uri?> _waitForRedirect(
    String redirectUri,
    String loginState,
    Future<Null> cancelled,
  ) async {
    final expected = Uri.parse(redirectUri);
    final redirect = Completer<Uri?>();

    // Ignore other links, such as shared recipes or an earlier login
    final subscription = ref.read(pAppLinksProvider).uriLinkStream.listen((
      uri,
    ) {
      if (redirect.isCompleted) return;
      if (uri.scheme != expected.scheme || uri.host != expected.host) return;
      if (uri.queryParameters['state'] != loginState) return;

      redirect.complete(uri);
    });

    try {
      return await Future.any([redirect.future, cancelled]).timeout(
        _loginTimeout,
        onTimeout: () => null,
      );
    } finally {
      await subscription.cancel();
    }
  }

  Future<bool> login(String accessToken) async {
    try {
      await ref.read(pAuthProvider.notifier).oidcLogin(accessToken);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> linkAccount(
    String accessToken,
    String username,
    String password,
  ) async {
    try {
      final dio = ref.read(pDioAuthProvider(accessToken));

      final client = OIDCControllerApi(dio);

      final response = await client.linkAccount(
        form: AuthLoginForm(username: username, password: password),
      );

      if (response.hasError) return false;

      await ref.read(pAuthProvider.notifier).setJwt(response.data!);

      return true;
    } catch (e) {
      return false;
    }
  }

  static String _generateRandomString(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final rand = Random.secure();
    return List.generate(
      length,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  static String _generateCodeChallenge(String codeVerifier) {
    final bytes = utf8.encode(codeVerifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  static Future<void> _openAuthUrl({
    required String clientId,
    required String redirectUri,
    required String state,
    required String codeChallenge,
    required List<String> scopes,
    required String authorizationEndpoint,
  }) async {
    final url = Uri.parse(authorizationEndpoint)
        .replace(
          queryParameters: {
            'client_id': clientId,
            'redirect_uri': redirectUri,
            'response_type': 'code',
            'scope': scopes.join(' '),
            'state': state,
            'code_challenge': codeChallenge,
            'code_challenge_method': 'S256',
          },
        )
        .toString();

    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}
