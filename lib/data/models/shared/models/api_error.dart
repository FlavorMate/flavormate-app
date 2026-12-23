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

  /// Tells errors with the same status apart, see [ApiErrorCode].
  final String? code;

  const ApiError(
    this.request,
    this.statusCode,
    this.statusText,
    this.message,
    this.id, {
    this.code,
  });
}

/// The codes from the server that the app treats differently.
abstract class ApiErrorCode {
  static const credentialsInvalid = 'CREDENTIALS_INVALID';
  static const accountExists = 'ACCOUNT_EXISTS';
  static const accountNotEnabled = 'ACCOUNT_NOT_ENABLED';
  static const accountNotVerified = 'ACCOUNT_NOT_VERIFIED';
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
