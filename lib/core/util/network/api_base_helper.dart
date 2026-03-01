import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:maksab/core/error/exceptions.dart';
import 'package:maksab/core/util/network/secret_key_interceptor.dart';
import 'package:maksab/core/util/network/token_interceptor.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

Map<String, String> headers = <String, String>{
  'Content-Type': 'application/json',
  'Accept': 'application/json',
};

List<Duration> generateExponentialDelays() {
  const int maxRetries = 50;
  const int initialDelaySeconds = 1;
  const int maxDelaySeconds = 300;
  final List<Duration> delays = [];
  for (int i = 0; i < maxRetries; i++) {
    final int delaySeconds = initialDelaySeconds * (1 << i);
    delays.add(
      Duration(
        seconds:
            delaySeconds > maxDelaySeconds ? maxDelaySeconds : delaySeconds,
      ),
    );
  }
  return delays;
}

/// Helper class for making API requests using Dio.
/// Handles common features like token refresh, smart retries,
/// and centralized error handling for DioException.
class ApiBaseHelper {
  final Dio dio;
  ApiBaseHelper({required this.dio}) {
    dio.interceptors.addAll({
      SecretKeyInterceptor(),
      TokenInterceptor(),
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final context = appNavigator.navigatorKey.currentContext;
          final lang =
              context != null
                  ? EasyLocalization.of(context)?.locale.languageCode ?? 'ar'
                  : 'ar';
          options.headers['Local'] = lang;
          return handler.next(options);
        },
      ),
      RetryInterceptor(
        dio: dio,
        retries: 2,
        retryDelays: generateExponentialDelays(),
        retryEvaluator: (DioException error, int attempt) {
          if (error.type == DioExceptionType.unknown ||
              error.error is HttpException) {
            return true;
          }
          return false;
        },
      ),
      if (kDebugMode)
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
        ),
    });
  }

  // -------------------- GET --------------------
  /// Sends a GET request to the specified [url].
  ///
  /// Optionally accepts [queryParameters].
  Future<Response> get({
    required String url,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final Response response = await dio.get(
        url,
        queryParameters: queryParameters,
      );
      return _returnResponse(response);
    } on Exception catch (error) {
      throw ServerException(message: handleException(error));
    }
  }

  Future<Response<ResponseBody>> getBinaryStream({
    required String url,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await dio.get<ResponseBody>(
      url,
      queryParameters: queryParameters,
      options: Options(responseType: ResponseType.stream),
    );
    // Here response is Response<ResponseBody>
    if (response.statusCode == 200 || response.statusCode == 201) {
      return response; // return full response, not response.data
    } else {
      throw ServerException(
        message: LocaleKeys.errorsMessage_something_went_wrong.tr(),
      );
    }
  }

  // -------------------- POST --------------------
  Future<Response> post({
    required String url,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final bool hasFile = body?.values.any((v) => v is MultipartFile) ?? false;
      dio.options.headers = {
        ...headers,
        'Content-Type': hasFile ? 'multipart/form-data' : 'application/json',
      };
      final data = (body != null && hasFile) ? FormData.fromMap(body) : body;
      final Response response = await dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
      );

      return _returnResponse(response);
    } on Exception catch (error) {
      throw ServerException(message: handleException(error));
    }
  }

  // -------------------- PATCH --------------------
  Future<Response> patch({
    required String url,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final bool hasFile = body?.values.any((v) => v is MultipartFile) ?? false;
      dio.options.headers = {
        ...headers,
        'Content-Type': hasFile ? 'multipart/form-data' : 'application/json',
      };
      final data = (body != null && hasFile) ? FormData.fromMap(body) : body;
      final Response response = await dio.patch(
        url,
        data: data,
        queryParameters: queryParameters,
      );
      return _returnResponse(response);
    } on Exception catch (error) {
      throw ServerException(message: handleException(error));
    }
  }

  // -------------------- PUT --------------------
  Future<Response> put({
    required String url,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final bool hasFile = body?.values.any((v) => v is MultipartFile) ?? false;
      dio.options.headers = {
        ...headers,
        'Content-Type': hasFile ? 'multipart/form-data' : 'application/json',
      };
      final data = (body != null && hasFile) ? FormData.fromMap(body) : body;
      final Response response = await dio.put(
        url,
        data: data,
        queryParameters: queryParameters,
      );
      return _returnResponse(response);
    } on Exception catch (error) {
      throw ServerException(message: handleException(error));
    }
  }

  // -------------------- DELETE --------------------
  Future<Response> delete({required String url, String? token}) async {
    try {
      dio.options.headers = {
        ...headers,
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final Response response = await dio.delete(url);
      return _returnResponse(response);
    } on Exception catch (error) {
      throw ServerException(message: handleException(error));
    }
  }

  // -------------------- RESPONSE HANDLER --------------------
  Response _returnResponse(Response? response) {
    if (response == null) {
      throw ServerException(message: LocaleKeys.errorsMessage_server_500.tr());
    }
    switch (response.statusCode) {
      case 200:
      case 201:
        return response;
      case 400:
      case 422:
        throw ServerException(
          message: response.data['message'],
          errorMap: response.data['errors'],
        );
      case 401:
        throw ServerException(message: response.data['message']);
      case 404:
        throw ServerException(message: 'Not Found');
      case 500:
        throw ServerException(
          message: LocaleKeys.errorsMessage_server_500.tr(),
        );
      default:
        throw ServerException(
          message: LocaleKeys.errorsMessage_no_internet.tr(),
        );
    }
  }
}

/// -------------------- Exception Handler --------------------
String handleException(Exception error) {
  if (error.toString().contains('SocketException')) {
    return tr(LocaleKeys.errorsMessage_check_internet_connection);
  } else if (error.runtimeType == DioException) {
    final DioException dioError = error as DioException;
    switch (dioError.type) {
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionTimeout:
        return LocaleKeys
            .errorsMessage_connection_timed_out_please_check_your_internet_speed
            .tr();
      case DioExceptionType.badResponse:
        var data = dioError.response?.data;
        if (data is List<int>) {
          try {
            data = json.decode(utf8.decode(data));
          } catch (e) {
            // ignore
          }
        }
        if (data is Map<String, dynamic>) {
          return data['message'] ??
              LocaleKeys.errorsMessage_there_was_an_error_responding.tr();
        }
        return LocaleKeys.errorsMessage_there_was_an_error_responding.tr();
      case DioExceptionType.connectionError:
        return LocaleKeys.errorsMessage_no_internet.tr();
      case DioExceptionType.badCertificate:
        return LocaleKeys.errorsMessage_something_went_wrong.tr();
      case DioExceptionType.unknown:
        if (dioError.error is SocketException) {
          return LocaleKeys.errorsMessage_no_internet.tr();
        }
        return LocaleKeys.errorsMessage_something_went_wrong.tr();
      default:
        return LocaleKeys.errorsMessage_something_went_wrong.tr();
    }
  } else {
    return LocaleKeys.errorsMessage_something_went_wrong.tr();
  }
}
