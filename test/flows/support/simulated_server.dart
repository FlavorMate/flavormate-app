import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'open_api.dart';

/// What the server answers. [body] is a text, bytes or JSON.
class Answer implements Exception {
  final int status;
  final Object? body;

  /// The name of the file, if the answer is one.
  final String? fileName;

  const Answer(this.status, [this.body, this.fileName]);

  static const nothing = Answer(204);
}

class ServerRequest {
  final String method;
  final Uri uri;
  final Object? body;
  final String? token;

  /// The values in the path, for example `id`.
  Map<String, String> parameters = const {};

  /// The account that sent the request.
  Json account = const {};

  ServerRequest(this.method, this.uri, this.body, this.token);

  /// The app also sends options that aren't set, as `page=`. The real server
  /// ignores them.
  late final Map<String, String> query = {
    for (final MapEntry(:key, :value) in uri.queryParameters.entries)
      if (value.isNotEmpty) key: value,
  };

  Json get json => body as Json;

  @override
  String toString() => '$method ${uri.path}${body is Json ? ' $body' : ''}';
}

class _Failure {
  final String operation;
  final Answer? answer;
  int remaining;

  _Failure(this.operation, this.answer, this.remaining);
}

/// A FlavorMate server that only exists in memory and remembers all changes.
///
/// It behaves like the real one as far as the flows need it. Every request and
/// answer is compared with the server's [OpenApi] description, and differences
/// are collected in [problems].
class SimulatedServer implements HttpClientAdapter {
  static const url = 'https://flavormate.example.com';
  static const username = 'anna';
  static const password = 'Correct-Horse-1';

  String version = '7.0.0';

  /// How long the server takes for an answer.
  Duration latency = const Duration(milliseconds: 40);

  /// How long saving takes, if it isn't [latency].
  Duration? saveLatency;

  /// Whether the server can be reached.
  bool online = true;

  /// How long new access tokens are valid.
  Duration tokenLifetime = const Duration(minutes: 5);

  final features = {
    'Ratings',
    'Registration',
    'Recovery',
    'Story',
    'OpenFoodFacts',
    'Share',
    'Import',
    'Export',
  };

  final accounts = <Json>[];
  final passwords = <String, String>{};
  final recipes = <Json>[];
  final drafts = <Json>[];
  final books = <Json>[];

  final stories = <Json>[];
  final storyDrafts = <Json>[];

  /// The devices that are logged in.
  final sessions = <Json>[];

  /// Accounts of other services that can be used for the login.
  final oidcLinks = <Json>[];

  /// The plugins for the import and export.
  late final plugins = <Json>[
    _plugin('flavormate', 'FlavorMate Plugin', const [
      'FileImport',
      'UrlImport',
    ]),
    _plugin('ld_json', 'Websites', const ['UrlImport'], export: false),
  ];

  /// The recipes of the day, the newest one first.
  final highlights = <Json>[];

  /// The stars for each recipe and account.
  final ratings = <String, Map<String, int>>{};

  /// The addresses that received a mail, and what it was for.
  final mails = <(String address, String subject)>[];

  /// Everything that was requested, in this order.
  final requests = <ServerRequest>[];

  /// Differences to the real server, and requests it doesn't know.
  final problems = <String>[];

  /// How many requests are not answered yet.
  int pending = 0;

  final _access = <String, (String account, String session)>{};
  final _tokenRoles = <String, List<Object?>>{};
  final _refresh = <String, (String account, String session)>{};
  final _images = <String, Uint8List>{};
  final _failures = <_Failure>[];
  int _ids = 0;
  int _ticks = 0;

  late final Map<String, Answer Function(ServerRequest)> _handlers = {
    'GET /v3/version': (_) => Answer(200, version),
    'GET /v3/features': (_) => Answer(200, features.toList()),
    'GET /v3/oidc2': (_) => const Answer(200, <Object>[]),

    // Login
    'POST /v3/auth/login': _login,
    'POST /v3/auth/refresh': _renew,
    'POST /v3/auth/logout': _logout,

    'POST /v3/registration': _register,
    'PUT /v3/recovery/password/reset': _recover,

    // Sessions
    'GET /v3/auth/sessions': (it) => _page(
      it,
      sessions
          .where((session) => session['_account'] == it.account['id'])
          .map(_public),
    ),
    'DELETE /v3/auth/sessions': (it) {
      final current = _refresh[it.token]!.$2;
      _endSessions(it.account, except: current);
      return Answer.nothing;
    },
    'DELETE /v3/auth/sessions/{id}': (it) {
      _endSession(_find(sessions, it.parameters['id'])['id'] as String);
      return Answer.nothing;
    },
    'GET /v3/oidc2/link': (it) => _page(it, oidcLinks),
    'DELETE /v3/oidc2/link/{providerId}/{subject}': (it) {
      final before = oidcLinks.length;
      oidcLinks.removeWhere(
        (link) =>
            link['providerId'] == it.parameters['providerId'] &&
            link['subject'] == it.parameters['subject'],
      );
      if (oidcLinks.length == before) throw error(404, 'NOT_FOUND');
      return Answer.nothing;
    },

    // Administration
    'GET /v3/admin/accounts': (it) => _page(it, accounts),
    'POST /v3/admin/account': (it) {
      final answer = _createAccount(it.json.cast(), enabled: true);
      return answer ?? Answer.nothing;
    },
    'PUT /v3/admin/account/{id}': (it) {
      final account = _find(accounts, it.parameters['id']);
      final password = it.json['password'] as String;
      if (!_isSecure(password)) return error(400, 'PASSWORD_TOO_WEAK');
      passwords[account['username'] as String] = password;
      _endSessions(account, except: _access[it.token]!.$2);
      return Answer.nothing;
    },
    'PUT /v3/admin/account/{id}/activeState': (it) {
      final account = _find(accounts, it.parameters['id']);
      if (it.json['enabled'] == false) _requireOtherAdmin(account);
      account['enabled'] = it.json['enabled'];
      return Answer.nothing;
    },
    'PUT /v3/admin/account/{id}/roles/{role}': (it) {
      final roles = _find(accounts, it.parameters['id'])['roles'] as List;
      final role = _requireAssignable(it.parameters['role']);
      if (!roles.contains(role)) roles.add(role);
      return Answer.nothing;
    },
    'DELETE /v3/admin/account/{id}/roles/{role}': (it) {
      final account = _find(accounts, it.parameters['id']);
      final role = _requireAssignable(it.parameters['role']);
      if (role == 'Admin') _requireOtherAdmin(account);
      (account['roles'] as List).remove(role);
      return Answer.nothing;
    },
    'DELETE /v3/admin/account/{id}': (it) {
      final account = _find(accounts, it.parameters['id']);
      _deleteAccount(account);
      return Answer.nothing;
    },

    // Import and export
    'GET /v3/import-export/import': (it) => Answer(
      200,
      plugins.where((it) => (it['import'] as List).isNotEmpty).toList(),
    ),
    'GET /v3/import-export/export': (it) =>
        Answer(200, plugins.where((it) => it['export'] == true).toList()),
    'POST /v3/import-export/import/{pluginId}': _import,
    'POST /v3/import-export/export/{pluginId}': (it) {
      _find(plugins, it.parameters['pluginId']);
      final labels = [
        for (final MapEntry(:key, :value) in (it.body as FormData).fields)
          if (key == 'recipe') _find(recipes, value)['label'],
      ];
      if (labels.isEmpty) return error(400, 'INVALID_REQUEST');
      return Answer(200, utf8.encode(labels.join('\n')), 'export.zip');
    },

    // Accounts
    'PUT /v3/accounts/{id}': _updateAccount,
    'POST /v3/accounts/{id}/avatar': (it) {
      final file = (it.body as FormData).files.single.value;
      if (file.length == 0) return error(400, 'IMAGE_UNSUPPORTED');
      final id = newId();
      _images[id] = photo;
      final avatar = {
        'id': id,
        'path': '/v3/accounts/${it.account['id']}/avatar/$id',
      };
      _editableAccount(it)['avatar'] = avatar;
      return Answer(200, avatar);
    },
    'DELETE /v3/accounts/{id}/avatar': (it) {
      _editableAccount(it)['avatar'] = null;
      return Answer.nothing;
    },
    'GET /v3/accounts/{id}/avatar/{file}': _image,
    'GET /v3/accounts/self': (it) => Answer(200, it.account),
    'POST /v3/accounts/self/delete': (it) {
      if (it.json['password'] != passwords[it.account['username']]) {
        return error(409, 'PASSWORD_WRONG');
      }
      _deleteAccount(it.account);
      return Answer.nothing;
    },
    'GET /v3/accounts': (it) => _page(it, accounts.map(_accountPreview)),
    'GET /v3/accounts/{id}': (it) => Answer(
      200,
      _accountPreview(_find(accounts, it.parameters['id'])),
    ),
    'GET /v3/accounts/{id}/recipes': (it) => _page(
      it,
      recipes
          .where((r) => (r['ownedBy'] as Json)['id'] == it.parameters['id'])
          .map(_recipePreview),
    ),
    'GET /v3/accounts/{id}/stories': (it) => _page(
      it,
      stories
          .where((s) => (s['ownedBy'] as Json)['id'] == it.parameters['id'])
          .map(_storyPreview),
    ),
    'GET /v3/accounts/{id}/books': (it) => _bookPage(it, (book) {
      final id = it.parameters['id'];
      return ((book['ownedBy'] as Json)['id'] == id ||
              _subscribers(book).contains(id)) &&
          (book['visible'] == true || _isOwner(book, it));
    }),

    // Lists
    'GET /v3/units': (it) => _page(it, _units(it.query['language']!)),
    'GET /v3/category-groups': (it) =>
        _page(it, _categoryGroups(it.query['language']!)),
    'GET /v3/categories': (it) => _page(it, _categories(it.query['language']!)),
    'GET /v3/categories/{id}': (it) => Answer(
      200,
      _find(
        _categories(it.query['language']!).toList(),
        it.parameters['id'],
      ),
    ),
    'GET /v3/categories/{id}/recipes': (it) => _page(
      it,
      _recipesWith('categories', it.parameters['id']).map(_recipePreview),
    ),
    'GET /v3/tags': (it) => _page(it, _tags),
    'GET /v3/tags/{id}': (it) =>
        Answer(200, _find(_tags.toList(), it.parameters['id'])),
    'GET /v3/tags/{id}/recipes': (it) => _page(
      it,
      _recipesWith('tags', it.parameters['id']).map(_recipePreview),
    ),
    'GET /v3/search': _search,
    'GET /v3/highlights': (it) => _page(it, [
      for (final (index, recipe) in highlights.indexed)
        {
          'id': '50000000-0000-4000-8000-${'$index'.padLeft(12, '0')}',
          'date': '2026-12-${'${20 - index}'.padLeft(2, '0')}',
          'diet': recipe['diet'],
          'recipe': _recipePreview(recipe),
          'cover': recipe['cover'],
        },
    ]),

    // Stories
    'GET /v3/stories': (it) => _page(it, stories.map(_storyPreview)),
    'GET /v3/stories/{id}': (it) => Answer(200, _storyJson(_story(it))),
    'POST /v3/stories/{id}': _editStory,
    'DELETE /v3/stories/{id}': (it) {
      final story = _story(it);
      if (!_isOwnerOrAdmin(story, it)) throw error(403, 'FORBIDDEN');
      stories.remove(story);
      return Answer.nothing;
    },
    'GET /v3/story-drafts': (it) => _page(
      it,
      storyDrafts
          .where((draft) => _isOwner(draft, it))
          .map(
            (draft) => _pick(
              _storyJson(draft),
              const ['id', 'label', 'recipe', 'cover', 'originId'],
            ),
          ),
    ),
    'POST /v3/story-drafts': (it) =>
        Answer(200, _newStoryDraft(it.account)['id']),
    'GET /v3/story-drafts/{id}': (it) =>
        Answer(200, _storyJson(_storyDraft(it))),
    'PUT /v3/story-drafts/{id}': (it) {
      final draft = _storyDraft(it);
      for (final MapEntry(:key, :value) in it.json.entries) {
        if (key == 'recipe') {
          if (value != null && recipes.every((it) => it['id'] != value)) {
            throw error(400, 'INVALID_REQUEST');
          }
          draft['_recipe'] = value;
        } else {
          final text = (value as String?)?.trim() ?? '';
          draft[key] = text.isEmpty ? null : text;
        }
      }
      return Answer.nothing;
    },
    'POST /v3/story-drafts/{id}': _publishStory,
    'DELETE /v3/story-drafts/{id}': (it) {
      storyDrafts.remove(_storyDraft(it));
      return Answer.nothing;
    },

    // Books
    'GET /v3/books': (it) => _bookPage(
      it,
      (book) =>
          _isOwner(book, it) || _subscribers(book).contains(it.account['id']),
    ),
    'GET /v3/books/own': (it) => _bookPage(it, (book) => _isOwner(book, it)),
    'POST /v3/books': (it) => Answer(
      200,
      _newBook(it.account, _requireText(it.json['label']))['id'],
    ),
    'GET /v3/books/{id}': (it) => Answer(200, _bookJson(_visibleBook(it))),
    'PUT /v3/books/{id}': _updateBook,
    'DELETE /v3/books/{id}': (it) {
      books.remove(_ownBook(it));
      return Answer.nothing;
    },
    'GET /v3/books/{id}/recipes': (it) {
      final ids = _visibleBook(it)['_recipes'] as List;
      return _page(
        it,
        recipes.where((it) => ids.contains(it['id'])).map(_recipePreview),
      );
    },
    'GET /v3/books/{bookId}/recipes/{recipeId}': (it) => Answer(
      200,
      (_visibleBook(it)['_recipes'] as List).contains(
        it.parameters['recipeId'],
      ),
    ),
    'PUT /v3/books/{bookId}/recipes/{recipeId}': (it) {
      final ids = _ownBook(it)['_recipes'] as List;
      final recipe = _find(recipes, it.parameters['recipeId']);
      if (!ids.contains(recipe['id'])) ids.add(recipe['id']);
      return Answer.nothing;
    },
    'DELETE /v3/books/{bookId}/recipes/{recipeId}': (it) {
      (_ownBook(it)['_recipes'] as List).remove(it.parameters['recipeId']);
      return Answer.nothing;
    },
    'GET /v3/books/{id}/subscriber': (it) => Answer(
      200,
      _subscribers(_visibleBook(it)).contains(it.account['id']),
    ),
    'PUT /v3/books/{id}/subscriber': (it) {
      final ids = _subscribers(_visibleBook(it));
      if (!ids.contains(it.account['id'])) ids.add(it.account['id']);
      return Answer.nothing;
    },
    'DELETE /v3/books/{id}/subscriber': (it) {
      _subscribers(_visibleBook(it)).remove(it.account['id']);
      return Answer.nothing;
    },

    // Recipes
    'GET /v3/recipes': (it) => _page(it, recipes.map(_recipePreview)),
    'GET /v3/recipes/search': (it) => _page(
      it,
      recipes
          .where(
            (recipe) => '${recipe['label']}'.toLowerCase().contains(
              it.query['query']!.toLowerCase(),
            ),
          )
          .map(_recipePreview),
    ),
    'GET /v3/recipes/random': (it) {
      // Everybody also eats what comes later in this list
      const diets = ['Meat', 'Fish', 'Vegetarian', 'Vegan'];
      final allowed = diets.skip(diets.indexOf(it.query['diet']!));
      final course = it.query['course'];
      return _page(
        it,
        recipes
            .where((it) => allowed.contains(it['diet']))
            .where((it) => course == null || it['course'] == course)
            .map(_recipePreview),
      );
    },
    'GET /v3/recipes/{id}': (it) => Answer(200, _public(_recipe(it))),
    'POST /v3/recipes/{id}': _editRecipe,
    'DELETE /v3/recipes/{id}': (it) {
      final recipe = _recipe(it);
      if (!_isOwnerOrAdmin(recipe, it)) throw error(403, 'FORBIDDEN');
      recipes.remove(recipe);
      highlights.remove(recipe);
      stories.removeWhere((it) => it['_recipe'] == recipe['id']);
      return Answer.nothing;
    },
    'PUT /v3/recipes/{id}/transfer': (it) {
      if (!(it.account['roles'] as List).contains('Admin')) {
        throw error(403, 'FORBIDDEN');
      }
      _recipe(it)['ownedBy'] = _accountPreview(
        _find(accounts, it.json['newOwner'] as String),
      );
      return Answer.nothing;
    },
    'POST /v3/share/{id}': (it) => Answer(200, '$url/s/${_recipe(it)['id']}'),
    'GET /v3/recipes/{id}/files': (it) =>
        _page(it, (_recipe(it)['files'] as List).cast()),
    'GET /v3/recipes/{id}/files/{file}': _image,
    'GET /v3/ratings/{recipeId}': _ratings,
    'PUT /v3/ratings/{recipeId}': (it) {
      final stars = it.json['rating'] as num;
      if (stars < 1 || stars > 5) throw error(400, 'INVALID_REQUEST');
      (ratings[it.parameters['recipeId']!] ??= {})[it.account['id'] as String] =
          stars.toInt();
      return Answer.nothing;
    },
    'DELETE /v3/ratings/{recipeId}': (it) {
      ratings[it.parameters['recipeId']]?.remove(it.account['id']);
      return Answer.nothing;
    },

    // Drafts
    'GET /v3/recipe-drafts': (it) => _page(it, drafts.map(_draftPreview)),
    'POST /v3/recipe-drafts': (it) {
      final draft = _newDraft(it.account);
      drafts.add(draft);
      return Answer(200, draft['id']);
    },
    'GET /v3/recipe-drafts/{id}': (it) => Answer(200, _public(_draft(it))),
    'PUT /v3/recipe-drafts/{id}': _updateDraft,
    'POST /v3/recipe-drafts/{id}': _publish,
    'DELETE /v3/recipe-drafts/{id}': (it) {
      drafts.remove(_draft(it));
      return Answer.nothing;
    },
    'GET /v3/recipe-drafts/{id}/files': (it) =>
        _page(it, (_draft(it)['files'] as List).cast()),
    'POST /v3/recipe-drafts/{id}/files': _upload,
    'GET /v3/recipe-drafts/{id}/files/{file}': _image,
    'DELETE /v3/recipe-drafts/{id}/files/{file}': _deleteFile,
  };

  SimulatedServer() {
    addAccount(username, 'Anna Example', password);
  }

  // ---------------------------------------------------------------------------
  // For tests

  Json addAccount(String username, String displayName, String password) {
    final account = {
      'id': newId(),
      'displayName': displayName,
      'username': username,
      'avatar': null,
      'diet': 'Meat',
      'email': '$username@example.com',
      'enabled': true,
      'verified': true,
      'firstLogin': false,
      'createdOn': _now(),
      'lastActivity': null,
      'roles': ['User', 'Import', 'Export'],
    };
    accounts.add(account);
    passwords[username] = password;
    return account;
  }

  /// The tokens the app stores after a login.
  Json newTokens([String username = SimulatedServer.username]) =>
      _newTokens(_account(username)['id'] as String, newId());

  Json _account(String username) =>
      accounts.firstWhere((it) => it['username'] == username);

  /// A book of [username]. The recipes have to exist already.
  Json addBook(
    String label, {
    String username = SimulatedServer.username,
    bool visible = false,
    List<Json> recipes = const [],
  }) => _newBook(_account(username), label)
    ..['visible'] = visible
    ..['_recipes'] = [for (final recipe in recipes) recipe['id']];

  /// A complete recipe of [username].
  Json addRecipe(
    String label, {
    String username = SimulatedServer.username,
    bool photo = false,
    List<String> tags = const [],
  }) {
    final account = _account(username);
    final recipe = _newRecipe(account)
      ..addAll({
        'label': label,
        'description': 'A recipe for testing',
        'cookTime': 'PT20M',
        'course': 'MainDish',
        'diet': 'Vegetarian',
        'serving': {'id': newId(), 'amount': 2.0, 'label': 'portions'},
        'ingredientGroups': [
          {
            'id': newId(),
            'index': 0,
            'label': null,
            'ingredients': [
              {
                'id': newId(),
                'index': 0,
                'label': 'Flour',
                'amount': 250.0,
                'unit': _units('en').first,
                'nutrition': {'id': newId()},
              },
            ],
          },
        ],
        'instructionGroups': [
          {
            'id': newId(),
            'index': 0,
            'label': null,
            'instructions': [
              {'id': newId(), 'index': 0, 'label': 'Mix everything.'},
            ],
          },
        ],
      });
    recipe['tags'] = [for (final tag in tags) _tag(tag)];
    if (photo) {
      final file = _newFile('recipes', recipe, SimulatedServer.photo)
        ..remove('temporary');
      recipe['files'] = [file];
      recipe['cover'] = file;
    }
    recipes.add(recipe);
    return recipe;
  }

  /// A draft that only has a name.
  Json addDraft(
    String label, {
    String username = SimulatedServer.username,
  }) {
    final draft = _newDraft(_account(username))..['label'] = label;
    drafts.add(draft);
    return draft;
  }

  /// A story of [username] about a recipe that exists already.
  Json addStory(
    String label,
    Json recipe, {
    String username = SimulatedServer.username,
  }) {
    final story = <String, dynamic>{
      'id': newId(),
      'label': label,
      'content': 'A story about ${recipe['label']}',
      'ownedBy': _accountPreview(_account(username)),
      '_recipe': recipe['id'],
      '_revision': 0,
    };
    stories.add(story);
    return story;
  }

  /// Changes the only recipe, as if somebody else published it.
  void changeRecipe(Json changes) {
    final recipe = recipes.single..addAll(changes);
    recipe['_revision'] = (recipe['_revision'] as int) + 1;
  }

  /// Lets the next requests fail. [operation] is for example
  /// `PUT /v3/recipe-drafts/{id}`. Without an [answer], the connection is lost.
  void failNext(String operation, {Answer? answer, int times = 1}) {
    _failures.add(_Failure(operation, answer, times));
  }

  /// Another device of [username] is logged in.
  Json addSession(
    String device, {
    String username = SimulatedServer.username,
  }) => _newSession(
    _account(username)['id'] as String,
    newId(),
    'FlavorMate/7.0.0 ($device; iOS 26.1)',
  );

  Json addOidcLink(String provider, String name) {
    final link = {
      'issuer': 'https://login.example.com',
      'subject': 'user/${newId()}',
      'name': name,
      'createdOn': _now(),
      'providerId': newId(),
      'providerName': provider,
      'icon': null,
    };
    oidcLinks.add(link);
    return link;
  }

  /// All access tokens become invalid, but logins can be renewed.
  void expireTokens() => _access.clear();

  /// Everybody has to log in again.
  void endAllSessions() {
    _access.clear();
    _refresh.clear();
    sessions.clear();
  }

  /// The requests of an operation, for example `PUT /v3/recipe-drafts/{id}`.
  List<ServerRequest> sent(String operation) => requests
      .where(
        (it) =>
            OpenApi.instance.find(it.method, it.uri.path)?.name == operation,
      )
      .toList();

  static Answer error(int status, String code, [String message = 'Error']) =>
      Answer(status, {
        'request': url,
        'statusCode': status,
        'statusText': code,
        'code': code,
        'message': message,
        'id': '',
      });

  /// Ids look random, but are the same in every run.
  String newId() {
    final number = (++_ids).toRadixString(16).padLeft(12, '0');
    return '00000000-0000-4000-8000-$number';
  }

  // ---------------------------------------------------------------------------
  // Requests

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    pending++;
    try {
      final bytes = BytesBuilder();
      if (requestStream != null) await requestStream.forEach(bytes.add);

      await Future<void>.delayed(
        options.method == 'GET' ? latency : saveLatency ?? latency,
      );

      return _toResponse(_answer(options, bytes.takeBytes()));
    } finally {
      pending--;
    }
  }

  Answer _answer(RequestOptions options, Uint8List bytes) {
    final lost = DioException.connectionError(
      requestOptions: options,
      reason: 'The simulated server is offline',
    );
    if (!online) throw lost;

    final authorization = options.headers['Authorization'] as String?;
    final request = ServerRequest(
      options.method,
      options.uri,
      _parseBody(options, bytes),
      authorization?.replaceFirst('Bearer ', ''),
    );
    requests.add(request);

    final operation = OpenApi.instance.find(request.method, request.uri.path);
    if (operation == null) {
      problems.add('The server has no $request');
      return error(404, 'NOT_FOUND');
    }
    request.parameters = operation.parameters.map(
      (key, value) => MapEntry(key, Uri.decodeComponent(value)),
    );

    final failure = _failures
        .where((it) => it.operation == operation.name)
        .firstOrNull;
    if (failure != null) {
      if (--failure.remaining == 0) _failures.remove(failure);
      if (failure.answer == null) throw lost;
      return failure.answer!;
    }

    final known = problems.length;
    final answer = _handle(operation, request);
    problems.addAll(operation.checkAnswer(answer.status, answer.body));
    problems.skip(known).forEach(printOnFailure);
    return answer;
  }

  Answer _handle(ApiOperation operation, ServerRequest request) {
    if (operation.role case final role?) {
      final tokens = role == 'Refresh' ? _refresh : _access;
      final owner = tokens[request.token];
      if (owner == null) return error(401, 'TOKEN_INVALID');
      request.account = accounts.firstWhere((it) => it['id'] == owner.$1);
      // New roles only apply after the token was renewed
      if (role != 'Refresh' && !_tokenRoles[request.token]!.contains(role)) {
        return error(403, 'FORBIDDEN');
      }
    }

    final wrong = operation.checkRequest(request.query, request.body);
    if (wrong.isNotEmpty) {
      problems.addAll(wrong);
      return error(400, 'INVALID_REQUEST', wrong.first);
    }

    final handler = _handlers[operation.name];
    if (handler == null) {
      problems.add("The simulated server doesn't support $operation yet");
      return error(404, 'NOT_FOUND');
    }

    try {
      final answer = handler(request);
      return Answer(
        answer.status,
        _withoutNulls(answer.body),
        answer.fileName,
      );
    } on Answer catch (answer) {
      return answer;
    } catch (error, stackTrace) {
      problems.add(
        'The simulated server failed at $request: $error\n$stackTrace',
      );
      rethrow;
    }
  }

  /// The real server leaves out empty fields.
  static Object? _withoutNulls(Object? json) => switch (json) {
    final Json map => {
      for (final MapEntry(:key, :value) in map.entries)
        if (value != null) key: _withoutNulls(value),
    },
    final Uint8List bytes => bytes,
    final List<dynamic> list => list.map(_withoutNulls).toList(),
    _ => json,
  };

  static Object? _parseBody(RequestOptions options, Uint8List bytes) {
    if (options.data is FormData) return options.data;
    if (bytes.isEmpty) return null;
    final text = utf8.decode(bytes);
    try {
      return jsonDecode(text);
    } on FormatException {
      return text;
    }
  }

  static ResponseBody _toResponse(Answer answer) {
    ResponseBody respond(List<int> bytes, String type) =>
        ResponseBody.fromBytes(
          bytes,
          answer.status,
          headers: {
            Headers.contentTypeHeader: [type],
            if (answer.fileName case final name?) 'filename': [name],
          },
        );

    return switch (answer.body) {
      null => ResponseBody.fromBytes(const [], answer.status),
      final Uint8List bytes when answer.fileName != null => respond(
        bytes,
        'application/zip',
      ),
      final Uint8List bytes => respond(bytes, 'image/webp'),
      final String text => respond(utf8.encode(text), 'text/plain'),
      final bool value => respond(utf8.encode('$value'), 'text/plain'),
      final json => respond(utf8.encode(jsonEncode(json)), 'application/json'),
    };
  }

  // ---------------------------------------------------------------------------
  // Login

  Answer _login(ServerRequest request) {
    final account = _findLogin(request.json['username'] as String);

    if (account == null ||
        passwords[account['username']] != request.json['password']) {
      return error(401, 'CREDENTIALS_INVALID');
    }
    if (account['enabled'] != true) return error(401, 'ACCOUNT_NOT_ENABLED');
    if (account['verified'] != true) return error(401, 'ACCOUNT_NOT_VERIFIED');

    return Answer(200, _newTokens(account['id'] as String, newId()));
  }

  Answer _renew(ServerRequest request) {
    final (account, session) = _refresh.remove(request.token)!;
    return Answer(200, _newTokens(account, session));
  }

  Answer _logout(ServerRequest request) {
    _endSession(_refresh[request.token]!.$2);
    return const Answer(200, true);
  }

  Json _newSession(String account, String id, String userAgent) {
    final session = {
      'id': id,
      'createdAt': _now(),
      'lastModifiedAt': _now(),
      'expiresAt': '2026-12-31T12:00:00.000Z',
      'revoked': false,
      'userAgent': userAgent,
      '_account': account,
    };
    sessions.add(session);
    return session;
  }

  /// The real server accepts access tokens until they expire.
  void _endSession(String id) {
    sessions.removeWhere((it) => it['id'] == id);
    _refresh.removeWhere((_, it) => it.$2 == id);
    _access.removeWhere((_, it) => it.$2 == id);
  }

  void _endSessions(Json account, {String? except}) {
    sessions
        .where((it) => it['_account'] == account['id'] && it['id'] != except)
        .map((it) => it['id'] as String)
        .toList()
        .forEach(_endSession);
  }

  Json _editableAccount(ServerRequest it) {
    final account = _find(accounts, it.parameters['id']);
    final isAdmin = (it.account['roles'] as List).contains('Admin');
    if (isAdmin || account['id'] == it.account['id']) return account;
    throw error(403, 'FORBIDDEN');
  }

  Answer _updateAccount(ServerRequest request) {
    final account = _editableAccount(request);
    final form = request.json;
    final email = (form['email'] as String?)?.trim();
    final password = form['newPassword'] as String?;

    if (email != null && email != account['email'] || password != null) {
      if (form['oldPassword'] == null) return error(400, 'PASSWORD_REQUIRED');
      if (form['oldPassword'] != passwords[account['username']]) {
        return error(409, 'PASSWORD_WRONG');
      }
    }
    if (email != null && email != account['email']) {
      if (!_isEmail(email)) return error(400, 'EMAIL_INVALID');
      if (accounts.any((it) => it != account && _isSame(it['email'], email))) {
        return error(409, 'EMAIL_TAKEN');
      }
      mails.add((account['email'] as String, 'email changed'));
      account['email'] = email;
    }
    if (password != null) {
      if (!_isSecure(password)) return error(400, 'PASSWORD_TOO_WEAK');
      passwords[account['username'] as String] = password;
      _endSessions(account, except: _access[request.token]!.$2);
    }
    if (form['displayName'] case final String name) {
      account['displayName'] = _requireText(name);
    }
    if (form['diet'] case final String diet) account['diet'] = diet;
    return Answer.nothing;
  }

  Answer _register(ServerRequest request) {
    final form = request.json.cast<String, String>();
    final problem = _createAccount(form, enabled: false);
    if (problem != null) return problem;

    mails.add((form['email']!.trim(), 'verify'));
    return const Answer(200, true);
  }

  /// Returns an answer if the account can't be created.
  Answer? _createAccount(Map<String, String> form, {required bool enabled}) {
    final username = form['username']!.trim();
    final displayName = form['displayName']!.trim();
    final email = form['email']!.trim();

    if (!_isSecure(form['password']!)) return error(400, 'PASSWORD_TOO_WEAK');
    if (!_isEmail(email)) return error(400, 'EMAIL_INVALID');
    if (username.isEmpty || displayName.isEmpty) {
      return error(400, 'INVALID_REQUEST');
    }
    if (_findLogin(username) != null || _findLogin(email) != null) {
      return error(409, 'ACCOUNT_EXISTS');
    }

    addAccount(username, displayName, form['password']!).addAll({
      'email': email,
      'enabled': enabled,
      'verified': enabled,
    });
    return null;
  }

  void _deleteAccount(Json account) {
    _requireOtherAdmin(account);
    _endSessions(account);
    accounts.remove(account);
    for (final items in [recipes, drafts, books, stories, storyDrafts]) {
      items.removeWhere(
        (item) => (item['ownedBy'] as Json)['id'] == account['id'],
      );
    }
  }

  static String _requireAssignable(String? role) {
    if (const ['Admin', 'Import', 'Export'].contains(role)) return role!;
    throw error(400, 'INVALID_REQUEST');
  }

  /// The server always needs an admin who can log in.
  void _requireOtherAdmin(Json account) {
    bool isAdmin(Json it) => (it['roles'] as List).contains('Admin');
    if (!isAdmin(account)) return;
    final others = accounts.where(
      (it) => it != account && isAdmin(it) && it['enabled'] == true,
    );
    if (others.isEmpty) throw error(409, 'LAST_ADMIN');
  }

  /// Always answers the same, so that nobody can find out who has an account.
  Answer _recover(ServerRequest request) {
    final email = request.json['email'] as String;
    final account = accounts
        .where((it) => _isSame(it['email'], email))
        .firstOrNull;
    if (account != null) mails.add((account['email'] as String, 'recovery'));
    return const Answer(200, true);
  }

  static bool _isSame(Object? a, String b) =>
      (a as String).toLowerCase() == b.toLowerCase();

  /// The account with this username or email address.
  Json? _findLogin(String name) => accounts
      .where(
        (it) => _isSame(it['username'], name) || _isSame(it['email'], name),
      )
      .firstOrNull;

  static bool _isSecure(String password) =>
      password.length >= 8 &&
      const ['[a-z]', '[A-Z]', '[0-9]', '[^a-zA-Z0-9_]'].every(
        (it) => password.contains(RegExp(it)),
      );

  static bool _isEmail(String address) => RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*$",
  ).hasMatch(address);

  Json _newTokens(String account, String session) {
    String token(Duration lifetime) {
      String encode(Json json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      final expires = DateTime.now().add(lifetime).millisecondsSinceEpoch;
      final payload = {
        'exp': expires ~/ 1000,
        'sub': account,
        'sid': session,
        'jti': newId(),
      };
      return '${encode({'alg': 'none'})}.${encode(payload)}.signature';
    }

    if (sessions.every((it) => it['id'] != session)) {
      _newSession(
        account,
        session,
        'FlavorMate/7.0.0 (This device; iOS 26.1)',
      );
    }

    final access = token(tokenLifetime);
    final refresh = token(const Duration(days: 7));
    _access[access] = (account, session);
    _tokenRoles[access] = [
      ..._find(accounts, account)['roles'] as List,
    ];
    _refresh[refresh] = (account, session);

    return {
      'access_token': access,
      'token_type': 'Bearer',
      'expires_in': tokenLifetime.inSeconds,
      'refresh_token': refresh,
    };
  }

  // ---------------------------------------------------------------------------
  // Lists

  Answer _page(ServerRequest request, Iterable<Json> all) {
    final items = all.toList();
    final page = int.parse(request.query['page'] ?? '0');
    final size = int.parse(request.query['pageSize'] ?? '6');

    final key = switch (request.query['orderBy']) {
      'CreatedOn' when items.any((it) => it.containsKey('createdAt')) =>
        'createdAt',
      'CreatedOn' => 'createdOn',
      'Label' => 'label',
      'Username' => 'username',
      'DisplayName' => 'displayName',
      _ => null,
    };
    if (key != null && items.every((it) => it.containsKey(key))) {
      items.sort((a, b) => '${a[key]}'.compareTo('${b[key]}'));
      if (request.query['orderDirection'] == 'Descending') {
        items.setAll(0, items.reversed.toList());
      }
    }

    final shown = size <= 0 ? items : items.skip(page * size).take(size);
    return Answer(200, {
      'metadata': {
        'totalElements': items.length,
        'pageSize': size,
        'currentPage': page + 1,
        'totalPages': size <= 0 ? 1 : (items.length / size).ceil(),
      },
      'data': shown.toList(),
    });
  }

  static List<Json> _units(String language) {
    Json unit(int id, String ref, String en, String de, [String? short]) => {
      'id': '10000000-0000-4000-8000-00000000000$id',
      'unitRef': {
        'id': '20000000-0000-4000-8000-00000000000$id',
        'description': ref,
      },
      'labelSg': language == 'de' ? de : en,
      'labelSgAbrv': short,
      'labelPl': null,
      'labelPlAbrv': null,
    };

    return [
      unit(1, 'gram', 'gram', 'Gramm', 'g'),
      unit(2, 'milliliter', 'milliliter', 'Milliliter', 'ml'),
      unit(3, 'piece', 'piece', 'Stück'),
    ];
  }

  /// Gives a recipe the categories with these English names.
  void setCategories(Json recipe, List<String> names) {
    recipe['categories'] = _categories(
      'en',
    ).where((it) => names.contains(it['label'])).toList();
  }

  Iterable<Json> _categories(String language) =>
      _categoryGroups(language).expand((it) => it['categories'] as List).cast();

  Iterable<Json> _recipesWith(String key, String? id) => recipes.where(
    (it) => (it[key] as List).any((item) => item['id'] == id),
  );

  Json _withRecipes(String key, String id, String label) {
    final found = _recipesWith(key, id);
    return {
      'id': id,
      'label': label,
      'recipeCount': found.length,
      'cover': found.map((it) => it['cover']).nonNulls.firstOrNull,
    };
  }

  /// Tags with the same name have the same id.
  final _tagIds = <String, String>{};

  Json _tag(String label) =>
      _withRecipes('tags', _tagIds[label] ??= newId(), label);

  /// Tags only exist as long as a recipe uses them.
  Iterable<Json> get _tags => _tagIds.keys
      .toList()
      .map(_tag)
      .where((it) => it['recipeCount'] as int > 0);

  Answer _search(ServerRequest request) {
    final query = request.query['query']!.toLowerCase();
    if (query.trim().isEmpty) return error(400, 'INVALID_REQUEST');
    final filter = request.query['filter']!.split(',');

    final results =
        [
              for (final it in accounts) ('Account', it, it['displayName']),
              for (final it in books)
                if (it['visible'] == true || _isOwner(it, request))
                  ('Book', _bookJson(it), it['label']),
              for (final it in _categories(request.query['language']!))
                ('Category', it, it['label']),
              for (final it in recipes) ('Recipe', it, it['label']),
              for (final it in stories) ('Story', _storyJson(it), it['label']),
              for (final it in _tags) ('Tag', it, it['label']),
            ]
            .where((it) => filter.contains(it.$1))
            .map(
              (it) => <String, dynamic>{
                'id': it.$2['id'],
                'source': it.$1,
                'label': it.$3,
                'cover':
                    ((it.$2['cover'] ?? it.$2['avatar']) as Json?)?['path'],
              },
            )
            .where((it) => '${it['label']}'.toLowerCase().contains(query))
            .toList();
    int length(Json it) => (it['label'] as String).length;
    results.sort((a, b) => length(a).compareTo(length(b)));
    return _page(request, results);
  }

  Answer _ratings(ServerRequest request) {
    final id = request.parameters['recipeId']!;
    final stars = ratings[id];
    if (stars == null || stars.isEmpty) return Answer.nothing;

    int count(int level) => stars.values.where((it) => it == level).length;
    return Answer(200, {
      'recipeId': id,
      for (var level = 1; level <= 5; level++) 'star$level': count(level),
      'total': stars.length,
      'average': stars.values.reduce((a, b) => a + b) / stars.length,
      'ownRating': stars[request.account['id']]?.toDouble(),
    });
  }

  List<Json> _categoryGroups(String language) {
    Json category(int id, String en, String de) => _withRecipes(
      'categories',
      '30000000-0000-4000-8000-00000000000$id',
      language == 'de' ? de : en,
    );

    return [
      {
        'id': '40000000-0000-4000-8000-000000000001',
        'label': language == 'de' ? 'Anlass' : 'Occasion',
        'categories': [
          category(1, 'Birthday', 'Geburtstag'),
          category(2, 'Picnic', 'Picknick'),
        ],
      },
      {
        'id': '40000000-0000-4000-8000-000000000002',
        'label': language == 'de' ? 'Jahreszeit' : 'Season',
        'categories': [
          category(3, 'Spring', 'Frühling'),
          category(4, 'Winter', 'Winter'),
        ],
      },
    ];
  }

  // ---------------------------------------------------------------------------
  // Books

  Json _newBook(Json account, String label) {
    final book = <String, dynamic>{
      'id': newId(),
      'version': 1,
      'createdOn': _now(),
      'lastModifiedOn': _now(),
      'ownedBy': _accountPreview(account),
      'label': label,
      'visible': false,
      '_recipes': <Object?>[],
      '_subscribers': <Object?>[],
    };
    books.add(book);
    return book;
  }

  Json _bookJson(Json book) {
    final ids = book['_recipes'] as List;
    final contents = recipes.where((it) => ids.contains(it['id']));
    return {
      ..._public(book),
      'cover': contents.map((it) => it['cover']).nonNulls.firstOrNull,
      'recipeCount': contents.length,
      'subscriberCount': _subscribers(book).length,
    };
  }

  Answer _bookPage(ServerRequest it, bool Function(Json book) test) =>
      _page(it, books.where(test).map(_bookJson));

  static List<dynamic> _subscribers(Json book) => book['_subscribers'] as List;

  static bool _isOwner(Json item, ServerRequest it) =>
      (item['ownedBy'] as Json)['id'] == it.account['id'];

  static bool _isOwnerOrAdmin(Json item, ServerRequest it) =>
      _isOwner(item, it) || (it.account['roles'] as List).contains('Admin');

  Json _book(ServerRequest it) =>
      _find(books, it.parameters['id'] ?? it.parameters['bookId']);

  Json _visibleBook(ServerRequest it) {
    final book = _book(it);
    if (book['visible'] == true || _isOwnerOrAdmin(book, it)) return book;
    throw error(403, 'FORBIDDEN');
  }

  Json _ownBook(ServerRequest it) {
    final book = _book(it);
    if (_isOwnerOrAdmin(book, it)) return book;
    throw error(403, 'FORBIDDEN');
  }

  Answer _updateBook(ServerRequest request) {
    final book = _ownBook(request);
    if (request.json['label'] case final String label) {
      book['label'] = _requireText(label);
    }
    if (request.json['visible'] case final bool visible) {
      book['visible'] = visible;
      if (!visible) _subscribers(book).clear();
    }
    return Answer.nothing;
  }

  static String _requireText(Object? text) {
    final result = (text as String).trim();
    return result.isEmpty ? throw error(400, 'INVALID_REQUEST') : result;
  }

  // ---------------------------------------------------------------------------
  // Recipes and drafts

  /// Later calls return a later time.
  String _now() => DateTime.utc(
    2026,
    12,
    1,
    12,
  ).add(Duration(seconds: _ticks++)).toIso8601String();

  static Json _find(List<Json> items, String? id) =>
      items.where((it) => it['id'] == id).firstOrNull ??
      (throw error(404, 'NOT_FOUND'));

  Json _recipe(ServerRequest it) => _find(recipes, it.parameters['id']);

  Json _draft(ServerRequest it) => _find(drafts, it.parameters['id']);

  /// Fields starting with `_` are only for the server.
  static Json _public(Json json) => {
    for (final MapEntry(:key, :value) in json.entries)
      if (!key.startsWith('_')) key: value,
  };

  static Json _pick(Json json, List<String> keys) => {
    for (final key in keys) key: json[key],
  };

  static Json _recipePreview(Json recipe) => _pick(recipe, const [
    'id',
    'createdOn',
    'label',
    'diet',
    'cookTime',
    'prepTime',
    'restTime',
    'cover',
  ]);

  static Json _draftPreview(Json draft) => _pick(draft, const [
    'id',
    'version',
    'createdOn',
    'lastModifiedOn',
    'label',
    'originId',
  ]);

  static Json _accountPreview(Json account) =>
      _pick(account, const ['id', 'displayName', 'username', 'avatar']);

  static T _copy<T>(T json) => jsonDecode(jsonEncode(json)) as T;

  Json _newRecipe(Json account) => {
    'id': newId(),
    'createdOn': _now(),
    'version': 1,
    'ownedBy': _accountPreview(account),
    'prepTime': 'PT0S',
    'cookTime': 'PT0S',
    'restTime': 'PT0S',
    'cover': null,
    'categories': <Object>[],
    'files': <Object>[],
    'tags': <Object>[],
    'url': null,
    '_revision': 0,
  };

  Json _newDraft(Json account) => {
    'id': newId(),
    'version': 1,
    'createdOn': _now(),
    'lastModifiedOn': _now(),
    'label': null,
    'originId': null,
    'ownedBy': _accountPreview(account),
    'description': null,
    'prepTime': 'PT0S',
    'cookTime': 'PT0S',
    'restTime': 'PT0S',
    'serving': <String, dynamic>{
      'id': newId(),
      'amount': null,
      'label': null,
    },
    'ingredientGroups': <Object>[],
    'instructionGroups': <Object>[],
    'categories': <Object>[],
    'tags': <Object>[],
    'course': null,
    'diet': null,
    'url': null,
    'cover': null,
    'files': <Object>[],
    '_cover': null,
    '_revision': null,
  };

  Answer _editRecipe(ServerRequest request) {
    final recipe = _recipe(request);
    final existing = drafts.where(
      (it) =>
          it['originId'] == recipe['id'] &&
          (it['ownedBy'] as Json)['id'] == request.account['id'],
    );
    if (existing.isNotEmpty) return Answer(200, existing.first['id']);

    final draft = _newDraft(request.account);
    for (final key in const [
      'label',
      'description',
      'prepTime',
      'cookTime',
      'restTime',
      'serving',
      'ingredientGroups',
      'instructionGroups',
      'categories',
      'course',
      'diet',
      'url',
    ]) {
      draft[key] = _copy(recipe[key]);
    }
    draft['tags'] = [for (final tag in recipe['tags'] as List) tag['label']];
    draft['files'] = [
      for (final file in recipe['files'] as List)
        _newFile('recipe-drafts', draft, _images[file['id']]!),
    ];
    draft['originId'] = recipe['id'];
    draft['_revision'] = recipe['_revision'];
    _sortFiles(draft, const []);
    drafts.add(draft);

    return Answer(200, draft['id']);
  }

  Answer _updateDraft(ServerRequest request) {
    final draft = _draft(request);
    final form = request.json;

    for (final MapEntry(:key, :value) in form.entries) {
      switch (key) {
        case 'serving':
          (draft['serving'] as Json).addAll(value as Json);
        case 'ingredientGroups':
          _updateRows(draft[key] as List, value as List, 'ingredients');
        case 'instructionGroups':
          _updateRows(draft[key] as List, value as List, 'instructions');
        case 'categories':
          final all = _categoryGroups(
            'en',
          ).expand((it) => it['categories'] as List).cast<Json>();
          draft['categories'] = [
            for (final id in value as List)
              all.firstWhere(
                (it) => it['id'] == id,
                orElse: () => throw error(400, 'INVALID_REQUEST'),
              ),
          ];
        case 'files':
          _sortFiles(draft, (value as List).cast());
        case 'cover':
          draft['_cover'] = value;
          _updateCover(draft);
        case 'prepTime' || 'cookTime' || 'restTime':
          draft[key] = _normalizeDuration(value as String);
        default:
          draft[key] = value is String && value.trim().isEmpty ? null : value;
      }
    }
    draft['version'] = (draft['version'] as int) + 1;

    return Answer.nothing;
  }

  /// `PT0H25M0S` becomes `PT25M`.
  static String _normalizeDuration(String value) {
    int part(String unit) =>
        int.parse(RegExp('(\\d+)$unit').firstMatch(value)?.group(1) ?? '0');
    final minutes = (part('D') * 24 + part('H')) * 60 + part('M');
    final result = [
      if (minutes >= 60) '${minutes ~/ 60}H',
      if (minutes % 60 > 0) '${minutes % 60}M',
      if (part('S') > 0) '${part('S')}S',
    ].join();
    return 'PT${result.isEmpty ? '0S' : result}';
  }

  /// Groups, ingredients and instructions that don't exist yet are created.
  /// [children] is only set for groups.
  void _updateRows(
    List<dynamic> rows,
    List<dynamic> forms, [
    String? children,
  ]) {
    for (final form in forms.cast<Json>()) {
      final id = form['id'] as String;
      if (form['delete'] == true) {
        rows.removeWhere((it) => it['id'] == id);
        continue;
      }

      var row = rows.cast<Json>().where((it) => it['id'] == id).firstOrNull;
      if (row == null) {
        row = <String, dynamic>{
          'id': id,
          'index': rows.length,
          'label': null,
        };
        if (children != null) row[children] = <Object>[];
        rows.add(row);
      }

      for (final MapEntry(:key, :value) in form.entries) {
        switch (key) {
          case 'ingredients' || 'instructions':
            _updateRows(row[key] as List, value as List);
          case 'unit':
            row['unit'] = value == null
                ? null
                : _units('en').firstWhere((it) => it['id'] == value);
          case 'nutrition':
            row['nutrition'] = {'id': newId(), ...value as Json};
          default:
            row[key] = value;
        }
      }
    }

    rows.sort((a, b) => (a['index'] as int).compareTo(b['index'] as int));
    for (final (index, row) in rows.indexed) {
      row['index'] = index;
    }
  }

  static List<String> _missing(Json draft) {
    bool complete(String groups, String rows) {
      final all = (draft[groups] as List).cast<Json>();
      return all.isNotEmpty &&
          all.every(
            (it) => (it[rows] as List).every((r) => r['label'] != null),
          );
    }

    final serving = draft['serving'] as Json;
    return [
      for (final key in const ['label', 'course', 'diet'])
        if (draft[key] == null) key,
      if (serving['amount'] == null || serving['label'] == null) 'serving',
      if (const [
        'prepTime',
        'cookTime',
        'restTime',
      ].every((it) => draft[it] == 'PT0S'))
        'prepTime/cookTime/restTime',
      if (!complete('ingredientGroups', 'ingredients')) 'ingredientGroups',
      if (!complete('instructionGroups', 'instructions')) 'instructionGroups',
    ];
  }

  static Json _plugin(
    String id,
    String name,
    List<String> import, {
    bool export = true,
  }) => {
    'id': id,
    'name': name,
    'version': '1.0.0',
    'author': 'FlavorMate',
    'import': import,
    'importShortDescription': 'Import from $name',
    'importLongDescription': 'Import recipes from $name into the app.',
    'importMimeTypes': ['application/zip'],
    'importExtensions': ['zip'],
    'export': export,
    'exportShortDescription': 'Export to $name',
    'exportLongDescription': 'Export recipes to $name.',
  };

  /// Creates a draft for each file and address, named after it.
  Answer _import(ServerRequest request) {
    final plugin = _find(plugins, request.parameters['pluginId']);
    final form = request.body as FormData;
    final names = [
      for (final file in form.files) file.value.filename!,
      for (final field in form.fields) field.value,
    ];
    if (names.isEmpty) return error(400, 'INVALID_REQUEST');
    final types = plugin['import'] as List;
    if (form.files.isNotEmpty && !types.contains('FileImport') ||
        form.fields.isNotEmpty && !types.contains('UrlImport')) {
      return error(400, 'INVALID_REQUEST');
    }

    final imported = [
      for (final name in names) _newDraft(request.account)..['label'] = name,
    ];
    drafts.addAll(imported);
    return Answer(200, [for (final draft in imported) draft['id']]);
  }

  Answer _publish(ServerRequest request) {
    final draft = _draft(request);

    final missing = _missing(draft);
    if (missing.isNotEmpty) {
      return error(400, 'DRAFT_INCOMPLETE', 'Missing: ${missing.join(', ')}');
    }

    var recipe = recipes
        .where((it) => it['id'] == draft['originId'])
        .firstOrNull;
    if (recipe == null) {
      recipe = _newRecipe(request.account);
      recipes.add(recipe);
    } else if (request.query['force'] != 'true' &&
        draft['_revision'] != recipe['_revision']) {
      return error(409, 'CHANGED_MEANWHILE');
    }

    final json = _copy(_public(draft))
      ..removeWhere(
        (key, _) => const {
          'id',
          'version',
          'createdOn',
          'lastModifiedOn',
          'originId',
          'ownedBy',
          'tags',
          'cover',
          'files',
        }.contains(key),
      );
    recipe.addAll(json);
    recipe['_revision'] = (recipe['_revision'] as int) + 1;
    recipe['version'] = (recipe['version'] as int) + 1;
    recipe['tags'] = [
      for (final tag in draft['tags'] as List) _tag(tag as String),
    ];

    final files = (draft['files'] as List).cast<Json>();
    final published = <Json>[
      for (final file in files)
        _newFile('recipes', recipe, _images[file['id']]!),
    ];
    for (final (index, file) in published.indexed) {
      file.remove('temporary');
      file['index'] = index;
    }
    final cover = files.indexWhere(
      (it) => it['id'] == (draft['cover'] as Json?)?['id'],
    );
    recipe['files'] = published;
    recipe['cover'] = cover < 0 ? null : published[cover];

    drafts.remove(draft);
    return Answer(200, recipe['id']);
  }

  // ---------------------------------------------------------------------------
  // Stories

  Json _story(ServerRequest it) => _find(stories, it.parameters['id']);

  Json _storyDraft(ServerRequest it) {
    final draft = _find(storyDrafts, it.parameters['id']);
    if (_isOwnerOrAdmin(draft, it)) return draft;
    throw error(403, 'FORBIDDEN');
  }

  /// A story or a draft with its recipe.
  Json _storyJson(Json story) {
    final recipe = recipes
        .where((it) => it['id'] == story['_recipe'])
        .firstOrNull;
    return {
      ..._public(story),
      'recipe': recipe == null ? null : _recipePreview(recipe),
      'cover': recipe?['cover'],
    };
  }

  Json _storyPreview(Json story) =>
      _pick(_storyJson(story), const ['id', 'label', 'cover']);

  Json _newStoryDraft(Json account, [Json? story]) {
    final draft = <String, dynamic>{
      'id': newId(),
      'label': story?['label'],
      'content': story?['content'],
      'originId': story?['id'],
      'ownedBy': _accountPreview(account),
      '_recipe': story?['_recipe'],
      '_revision': story?['_revision'],
    };
    storyDrafts.add(draft);
    return draft;
  }

  Answer _editStory(ServerRequest request) {
    final story = _story(request);
    if (!_isOwnerOrAdmin(story, request)) throw error(403, 'FORBIDDEN');
    final draft =
        storyDrafts
            .where((it) => it['originId'] == story['id'])
            .where((it) => _isOwner(it, request))
            .firstOrNull ??
        _newStoryDraft(request.account, story);
    return Answer(200, draft['id']);
  }

  Answer _publishStory(ServerRequest request) {
    final draft = _storyDraft(request);
    if ([
      draft['label'],
      draft['content'],
      draft['_recipe'],
    ].any((it) => it == null)) {
      return error(400, 'DRAFT_INCOMPLETE');
    }

    Json story;
    if (draft['originId'] == null) {
      story = {'id': newId(), 'ownedBy': draft['ownedBy'], '_revision': 0};
      stories.add(story);
    } else {
      story = _find(stories, draft['originId'] as String);
      if (request.query['force'] != 'true' &&
          story['_revision'] != draft['_revision']) {
        return error(409, 'CHANGED_MEANWHILE');
      }
    }
    story
      ..addAll(_pick(draft, const ['label', 'content', '_recipe']))
      ..['_revision'] = (story['_revision'] as int) + 1;
    storyDrafts.remove(draft);
    return Answer(200, story['id']);
  }

  // ---------------------------------------------------------------------------
  // Images

  Json _newFile(String root, Json owner, Uint8List bytes) {
    final id = newId();
    _images[id] = bytes;
    return {
      'id': id,
      'index': 0,
      'temporary': true,
      'path': '/v3/$root/${owner['id']}/files/$id',
    };
  }

  Answer _upload(ServerRequest request) {
    final draft = _draft(request);
    final file = (request.body as FormData).files.single.value;
    if (file.length == 0) return error(400, 'IMAGE_UNSUPPORTED');

    final added = _newFile('recipe-drafts', draft, photo);
    (draft['files'] as List).add(added);
    _sortFiles(draft, const []);
    return Answer(200, added);
  }

  Answer _deleteFile(ServerRequest request) {
    final draft = _draft(request);
    final files = draft['files'] as List;
    files.remove(_find(files.cast(), request.parameters['file']));
    _sortFiles(draft, const []);
    return Answer.nothing;
  }

  /// Images that are missing in [ids] stay at the end.
  void _sortFiles(Json draft, List<String> ids) {
    final files = (draft['files'] as List).cast<Json>();
    draft['files'] = [
      for (final id in ids) _find(files, id),
      ...files.where((it) => !ids.contains(it['id'])),
    ];
    for (final (index, file) in (draft['files'] as List).indexed) {
      file['index'] = index;
    }
    _updateCover(draft);
  }

  /// Without a choice, the newest image is the cover.
  void _updateCover(Json draft) {
    final files = (draft['files'] as List).cast<Json>().toList();
    final chosen = files.where((it) => it['id'] == draft['_cover']).firstOrNull;
    files.sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));
    draft['cover'] = chosen ?? files.lastOrNull;
  }

  Answer _image(ServerRequest request) {
    final bytes = _images[request.parameters['file']];
    return bytes == null ? error(404, 'NOT_FOUND') : Answer(200, bytes);
  }

  /// The photo used for every image.
  static final Uint8List photo = File(
    'test/_resources/recipe_files/0b1564ca-b2ba-4378-ac48-02266ca78aab.webp',
  ).readAsBytesSync();
}
