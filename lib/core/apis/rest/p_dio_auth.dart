import 'package:dio/dio.dart';
import 'package:flavormate/core/apis/rest/p_http_client_adapter.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/p_sp_current_server.dart';
import 'package:flavormate/core/utils/u_localizations.dart';
import 'package:flavormate/data/repositories/core/user_agent/p_user_agent.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_dio_auth.g.dart';

@Riverpod(keepAlive: true)
class PDioAuth extends _$PDioAuth {
  @override
  Dio build(String authHeader) {
    final server = ref.watch(pSPCurrentServerProvider);
    if (server == null) throw Exception('No server specified');

    final userAgent = ref.watch(pUserAgentProvider).value;

    final language = currentLanguage().name;

    final dio = Dio()
      ..httpClientAdapter = ref.watch(pHttpClientAdapterProvider)();
    // Add base configuration
    dio.options.baseUrl = server;
    dio.options.connectTimeout = const Duration(seconds: 15);
    dio.options.receiveTimeout = const Duration(seconds: 15);
    dio.options.headers['Accept'] = 'application/json, text/plain';
    dio.options.headers['Accept-Language'] = language;
    dio.options.headers['Authorization'] = 'Bearer $authHeader';
    dio.options.headers['User-Agent'] = userAgent;

    return dio;
  }
}
