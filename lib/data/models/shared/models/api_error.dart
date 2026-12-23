import 'package:dart_mappable/dart_mappable.dart';
import 'package:dio/dio.dart';

part 'api_error.mapper.dart';

@MappableClass()
class ApiError with ApiErrorMappable {
  final String request;
  final int statusCode;
  final String statusText;
  final String message;
  final String? id;

  const ApiError(
    this.request,
    this.statusCode,
    this.statusText,
    this.message,
    this.id,
  );
}

/// A failed request without an error from FlavorMate, for example if the server
/// couldn't be reached.
///
/// Without any answer, [statusCode] is 0.
class UnknownApiError extends ApiError {
  UnknownApiError(DioException exception)
    : super(
        exception.requestOptions.path,
        exception.response?.statusCode ?? 0,
        exception.response?.statusMessage ?? '',
        exception.message ?? '',
        null,
      );
}
