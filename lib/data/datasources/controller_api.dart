import 'dart:convert';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:dio/dio.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:flavormate/data/models/shared/models/api_error.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';

abstract class ControllerApi {
  static T? nullMapper<T>(_) => null;

  final Dio _dio;

  const ControllerApi(this._dio);

  Future<ApiResponse<T>> delete<T>({
    required String url,
    required T? Function(dynamic) mapper,
  }) async {
    try {
      final response = await _dio.delete(url);

      final result = mapper(response.data);

      return ApiResponse.fromData(result);
    } on DioException catch (e) {
      return ApiResponse.fromError(_toError(e));
    }
  }

  Future<ApiResponse<T>> get<T>({
    required String url,
    required T? Function(dynamic) mapper,
    Map<String, dynamic>? queryParameters,
    Duration? timeout,
  }) async {
    try {
      final response = await _dio.get(
        url,
        queryParameters: queryParameters,
        options: timeout.let((it) => Options(receiveTimeout: it)),
      );

      final result = mapper(response.data);

      return ApiResponse.fromData(result);
    } on DioException catch (e) {
      if (e.response == null || e.response!.data is! Map) rethrow;

      final error = ApiErrorMapper.fromMap(e.response!.data);
      return ApiResponse.fromError(error);
    }
  }

  Future<ApiResponse<T>> put<T>({
    required String url,
    required T? Function(dynamic) mapper,
    String? data,
    Duration? timeout,
  }) async {
    try {
      final response = await _dio.put(
        url,
        data: data,
        options: timeout.let((it) => Options(receiveTimeout: it)),
      );

      final result = mapper(response.data);

      return ApiResponse.fromData(result);
    } on DioException catch (e) {
      return ApiResponse.fromError(_toError(e));
    }
  }

  Future<ApiResponse<T>> post<T>({
    required String url,
    required T? Function(dynamic) mapper,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Duration? timeout,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: timeout.let((it) => Options(receiveTimeout: it)),
      );

      final result = mapper(response.data);

      return ApiResponse.fromData(result);
    } on DioException catch (e) {
      return ApiResponse.fromError(_toError(e));
    }
  }

  Future<ApiResponse<T>> postBinary<T>({
    required String url,
    required T? Function(String, dynamic) mapper,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Duration? timeout,
    ResponseType? responseType,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: timeout.let(
          (it) => Options(receiveTimeout: it, responseType: .bytes),
        ),
      );

      final fileName = response.headers.value('filename')!;

      final result = mapper(fileName, response.data);

      return ApiResponse.fromData(result);
    } on DioException catch (e) {
      return ApiResponse.fromError(_toError(e));
    }
  }

  /// Also covers requests without an answer, so that callers only have to check
  /// [ApiResponse.hasError].
  static ApiError _toError(DioException exception) {
    final data = _decodeBytes(exception.response?.data);

    if (data is Map<String, dynamic>) {
      try {
        return ApiErrorMapper.fromMap(data);
      } on MapperException {
        // The error doesn't come from FlavorMate
      }
    }

    return UnknownApiError(exception);
  }

  /// Requests for binary data also receive errors as bytes.
  static dynamic _decodeBytes(dynamic data) {
    if (data is! List<int>) return data;

    try {
      return jsonDecode(utf8.decode(data));
    } on FormatException {
      return null;
    }
  }
}
