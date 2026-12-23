import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

typedef Json = Map<String, dynamic>;

/// The description of the server's API.
///
/// `openapi.yaml` is a copy of `docs/api/openapi.yaml` in flavormate-server.
class OpenApi {
  static const path = 'test/_resources/server/openapi.yaml';

  final Json _paths;
  final Json _schemas;

  OpenApi._(this._paths, this._schemas);

  static final OpenApi instance = _load();

  static OpenApi _load() {
    final yaml = loadYaml(File(path).readAsStringSync());
    final json = jsonDecode(jsonEncode(yaml)) as Json;
    return OpenApi._(
      json['paths'] as Json,
      (json['components'] as Json)['schemas'] as Json,
    );
  }

  /// Returns null if the server has no such endpoint.
  ApiOperation? find(String method, String path) {
    final segments = _split(path);
    ApiOperation? best;

    for (final MapEntry(key: template, value: methods) in _paths.entries) {
      final expected = _split(template);
      if (expected.length != segments.length) continue;

      final parameters = <String, String>{};
      var matches = true;
      for (var i = 0; i < expected.length && matches; i++) {
        if (expected[i].startsWith('{')) {
          final name = expected[i].substring(1, expected[i].length - 1);
          parameters[name] = segments[i];
        } else {
          matches = expected[i] == segments[i];
        }
      }

      final operation = (methods as Json)[method.toLowerCase()] as Json?;
      if (!matches || operation == null) continue;

      // /recipes/random is more specific than /recipes/{id}
      if (best == null || parameters.length < best.parameters.length) {
        best = ApiOperation._(this, method, template, parameters, operation);
      }
    }

    return best;
  }

  static List<String> _split(String path) =>
      path.split('/').where((it) => it.isNotEmpty).toList();

  List<String> check(Object? value, Json schema, String at) {
    if (schema[r'$ref'] case final String ref) {
      return check(value, _schemas[ref.split('/').last] as Json, at);
    }

    if (schema['anyOf'] case final List<dynamic> options) {
      final results = options.map((it) => check(value, it as Json, at));
      if (results.any((it) => it.isEmpty)) return const [];
      return results.reduce((a, b) => a.length <= b.length ? a : b);
    }

    final types = switch (schema['type']) {
      final String type => [type],
      final List<dynamic> types => types.cast<String>(),
      _ => const <String>[],
    };
    if (types.isNotEmpty && !types.any((it) => _hasType(value, it))) {
      return ['$at has to be ${types.join(' or ')}, but is $value'];
    }

    return [
      if (schema['enum'] case final List<dynamic> values
          when !values.contains(value))
        '$at has the unknown value $value',
      if (schema['pattern'] case final String pattern
          when value is String && !RegExp(pattern).hasMatch(value))
        '$at has the invalid value "$value"',
      if (value is List && schema['items'] != null)
        for (final (index, item) in value.indexed)
          ...check(item, schema['items'] as Json, '$at[$index]'),
      if (value is Map && schema['properties'] != null)
        ..._checkObject(value, schema, at),
    ];
  }

  List<String> _checkObject(
    Map<dynamic, dynamic> value,
    Json schema,
    String at,
  ) {
    final properties = schema['properties'] as Json;
    final required = (schema['required'] as List?) ?? const [];

    return [
      for (final name in required)
        if (!value.containsKey(name)) '$at.$name is missing',
      for (final MapEntry(:key, value: item) in value.entries)
        if (properties[key] case final Json property)
          ...check(item, property, '$at.$key')
        else
          '$at.$key is unknown',
    ];
  }

  static bool _hasType(Object? value, String type) => switch (type) {
    'null' => value == null,
    'string' => value is String,
    'integer' => value is int,
    'number' => value is num,
    'boolean' => value is bool,
    'array' => value is List,
    'object' => value is Map,
    _ => false,
  };
}

class ApiOperation {
  final OpenApi _api;
  final String method;
  final String template;

  /// The values in the path.
  final Map<String, String> parameters;
  final Json _json;

  ApiOperation._(
    this._api,
    this.method,
    this.template,
    this.parameters,
    this._json,
  );

  String get name => '$method $template';

  /// `User`, `Refresh` or another role, or null if no token is needed.
  String? get role {
    final security = _json['security'] as List?;
    if (security == null || security.isEmpty) return null;
    final roles = (security.first as Json).values.first as List;
    return roles.isEmpty ? 'User' : roles.first as String;
  }

  List<String> checkRequest(Map<String, String> query, Object? body) {
    final parameters = [
      for (final it in (_json['parameters'] as List?) ?? const []) it as Json,
    ].where((it) => it['in'] == 'query');
    final names = parameters.map((it) => it['name']).toSet();

    final content = (_json['requestBody'] as Json?)?['content'] as Json?;
    final bodySchema = content?['application/json'] as Json?;

    return [
      for (final name in query.keys)
        if (!names.contains(name)) '$this: the parameter $name is unknown',
      for (final parameter in parameters)
        if (query[parameter['name']] case final String value)
          ..._api
              .check(
                (parameter['schema'] as Json)['type'] == 'array'
                    ? value.split(',')
                    : _parse(value),
                parameter['schema'] as Json,
                'the parameter ${parameter['name']}',
              )
              .map((it) => '$this: $it')
        else if (parameter['required'] == true)
          '$this: the parameter ${parameter['name']} is missing',
      if (bodySchema != null)
        ..._api
            .check(body, bodySchema['schema'] as Json, 'the body')
            .map((it) => '$this: $it'),
    ];
  }

  /// Query parameters are always texts.
  static Object _parse(String value) =>
      int.tryParse(value) ?? bool.tryParse(value) ?? value;

  List<String> checkAnswer(int status, Object? body) {
    final responses = _json['responses'] as Json;
    final response = (responses['$status'] ?? responses['default']) as Json?;
    if (response == null) return ['$this never answers $status'];
    if (status < 400 && responses['$status'] == null) {
      return ['$this never answers $status'];
    }

    final content = response['content'] as Json?;
    if (content == null) {
      return [if (body != null) '$this answers $status without a body'];
    }

    final schema = (content['application/json'] as Json?)?['schema'];
    if (schema == null) return const [];

    return _api
        .check(body, schema as Json, 'the answer')
        .map((it) => '$this: $it')
        .toList();
  }

  @override
  String toString() => name;
}
