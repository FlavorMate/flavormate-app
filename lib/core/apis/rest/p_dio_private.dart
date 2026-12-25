import 'package:dio/dio.dart';
import 'package:flavormate/core/apis/rest/p_http_client_adapter.dart';
import 'package:flavormate/core/auth/providers/p_auth.dart';
import 'package:flavormate/core/auth/providers/p_auth_header.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/p_sp_current_server.dart';
import 'package:flavormate/core/utils/u_localizations.dart';
import 'package:flavormate/data/repositories/core/user_agent/p_user_agent.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_dio_private.g.dart';

@Riverpod(keepAlive: true)
class PDioPrivate extends _$PDioPrivate {
  static const retryDuration = Duration(seconds: 1);
  static const maxRetries = 3;

  @override
  Dio build() {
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
    dio.options.headers['Accept'] =
        'application/json, text/plain, image/webp, application/zip';
    dio.options.headers['Accept-Language'] = language;
    dio.options.headers['User-Agent'] = userAgent;

    // Retries need their own Dio. In `dio`, a failed retry would wait in the error
    // queue behind the handler that is waiting for the retry.
    final retryDio = Dio(dio.options)
      ..httpClientAdapter = dio.httpClientAdapter;

    // Add interceptors for token management
    dio.interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            options.headers['Authorization'] = await ref
                .read(pAuthHeaderProvider.notifier)
                .authHeader();
          } catch (_) {}

          return handler.next(options);
        },
      ),
      QueuedInterceptorsWrapper(
        onError: (error, handler) async {
          if (!_shouldRetry(error)) return handler.next(error);

          final options = error.requestOptions;

          for (var attempt = 1; attempt <= maxRetries; attempt++) {
            await Future.delayed(retryDuration * attempt);

            try {
              final authHeader = await ref
                  .read(pAuthHeaderProvider.notifier)
                  .authHeader(forceRefresh: true);

              // The refresh token was rejected and the user is logged out
              if (authHeader == null) return handler.next(error);

              options.headers['Authorization'] = authHeader;

              // Form data can only be sent once
              final data = options.data;
              if (data is FormData) options.data = data.clone();

              return handler.resolve(await retryDio.fetch(options));
            } on DioException catch (e) {
              // Only a 401 is about the login, so pass on everything else
              if (!_shouldRetry(e)) return handler.next(e);
            } catch (_) {
              return handler.next(error);
            }
          }

          // The server keeps rejecting new tokens
          await ref.read(pAuthProvider.notifier).expireSession();

          return handler.next(error);
        },
      ),
    ]);

    // Keep the Dio instance alive
    ref.keepAlive();

    return dio;
  }

  bool _shouldRetry(DioException error) {
    final statusCode = error.response?.statusCode;
    return switch (error.type) {
          DioExceptionType.badResponse => true,
          _ => false,
        } &&
        statusCode == 401;
  }
}
