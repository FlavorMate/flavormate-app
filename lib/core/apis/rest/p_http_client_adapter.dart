import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_http_client_adapter.g.dart';

/// Creates the connection to the server for every [Dio].
///
/// Tests override it to run the whole app with a simulated server.
@Riverpod(keepAlive: true)
class PHttpClientAdapter extends _$PHttpClientAdapter {
  @override
  HttpClientAdapter Function() build() => HttpClientAdapter.new;
}
