import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:uber_type_driver/models/app_error_model.dart';
import 'package:uber_type_driver/providers/_mixins.dart';
import 'package:uber_type_driver/utils/extensions.dart';
import '_mixins_api.dart';

class WebAPIService with WebAPIMixin, MixinAPIProvider {
  WebAPIService._initialise()
      : _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          responseHeader: false,
          responseBody: true,
          requestBody: true,
          requestHeader: true,
          logPrint: (object) => debugPrint(object.toString()),
        ),
      );
    }
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _logApi(
            'REQUEST[${options.method}] => ${options.uri}\n'
            'Headers: ${_formatForLog(options.headers)}\n'
            'Query: ${_formatForLog(options.queryParameters)}\n'
            'Body: ${_formatForLog(options.data)}',
          );
          handler.next(options);
        },
        onResponse: (response, handler) {
          final msg =
              'RESPONSE[${response.statusCode}] => ${response.requestOptions.method} ${response.requestOptions.uri}\n'
              'Data: ${_formatForLog(response.data)}';
          _logApi(msg);
          myLog(
            response.data,
            '${response.requestOptions.method} ${response.requestOptions.path}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          final msg =
              'ERROR[${error.response?.statusCode}] => ${error.requestOptions.method} ${error.requestOptions.uri}\n'
              'Message: ${error.message}\n'
              'Response: ${_formatForLog(error.response?.data)}';
          _logApi(msg);
          myLog(
            error.response?.data ?? error.message,
            'ERROR ${error.requestOptions.method} ${error.requestOptions.path}',
          );
          handler.next(error);
        },
      ),
    );
  }

  factory WebAPIService() => WebAPIService._initialise();

  final Dio _dio;

  Dio get dio => _dio;

  static void _logApi(String message) {
    final fullText = '[API_RESPONSE] $message';
    for (final line in fullText.split('\n')) {
      if (line.length <= 800) {
        debugPrint(line);
      } else {
        for (int i = 0; i < line.length; i += 800) {
          final end = (i + 800 < line.length) ? i + 800 : line.length;
          debugPrint(line.substring(i, end));
        }
      }
    }
    developer.log(message, name: 'API_LOG');
  }

  static String _formatForLog(dynamic data) {
    if (data == null) return 'null';
    try {
      if (data is FormData) {
        return const JsonEncoder.withIndent('  ').convert({
          'fields': Map.fromEntries(data.fields),
          'files': data.files
              .map((f) => {'key': f.key, 'filename': f.value.filename})
              .toList(),
        });
      }
      if (data is Map || data is List) {
        return const JsonEncoder.withIndent('  ').convert(data);
      }
      return data.toString();
    } catch (_) {
      return data.toString();
    }
  }

  Future<bool> initTokenToHeader({bool initToken = true}) =>
      getTokenFromSharedPref().then((token) {
        if (_dio.options.headers.containsKey('Authorization')) {
          _dio.options.headers.remove('Authorization');
        }
        if (initToken && (token?.trim().isNotEmpty ?? false)) {
          _dio.options.headers['Authorization'] = 'Token ${token!.trim()}';
          debugPrint('Authorization==>Token ${token.trim()}');
        }
        return true;
      });

  /// Initialize language code in header.
  Future<bool> initLangPrefToHeader() =>
      getLanguageSharedPref().then((languageCode) async {
        _dio.options.headers['lang'] = languageCode ?? 'en';
        return true;
      });

  /// Initializes the tenant code in the header.
  Future<bool> initTenantPrefToHeader() =>
      getTenantCodeSharedPref().then((tenantCode) async {
        _dio.options.headers['tenant'] = tenantCode ?? '0';
        return true;
      });

  Future<Response<dynamic>> getRequest(
    String url, {
    bool requiresAuth = true,
    Map<String, dynamic>? queryParameters,
  }) async {
    await initTokenToHeader(initToken: requiresAuth);
    return _dio.get(url, queryParameters: queryParameters);
  }

  Future<Response<dynamic>> postRequest(
    String url, {
    dynamic data,
    bool requiresAuth = true,
  }) async {
    await initTokenToHeader(initToken: requiresAuth);
    return _dio.post(
      url,
      data: data,
      options: data is FormData
          ? Options(contentType: 'multipart/form-data')
          : null,
    );
  }

  Future<Response<dynamic>> patchRequest(
    String url, {
    dynamic data,
    bool requiresAuth = true,
  }) async {
    await initTokenToHeader(initToken: requiresAuth);
    return _dio.patch(
      url,
      data: data,
      options: data is FormData
          ? Options(contentType: 'multipart/form-data')
          : null,
    );
  }

  static String extractErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        for (final key in ['detail', 'error', 'message', 'Message']) {
          final value = data[key];
          if (value != null && value.toString().trim().isNotEmpty) {
            return value.toString().trim();
          }
        }
        for (final entry in data.entries) {
          final val = entry.value;
          if (val is List && val.isNotEmpty) {
            return '${entry.key}: ${val.first}';
          }
          if (val != null && val.toString().trim().isNotEmpty) {
            return '${entry.key}: $val';
          }
        }
      } else if (data is String && data.trim().isNotEmpty) {
        return data.trim();
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Request timed out. Please try again.';
        case DioExceptionType.connectionError:
          return 'No internet connection. Please check your network.';
        default:
          return error.message ?? 'Something went wrong. Please try again.';
      }
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<T> executeAPI<T>({
    required Future<Response<dynamic>> methodToCall,
    required FutureOr<T> Function(
      Map<dynamic, dynamic> value,
    ) converter,
    Function(AppError msg)? onError,
    Function(T value)? onSuccess,
    Function? functionToRefresh,
  }) {
    return methodToCall
        .then(validateResStatusData)
        .then(converter)
        .then((value) {
      onSuccess?.call(value);
      return value;
    }).catchError((ex) {
      onDioError(
        ex,
        'APIRequest',
        apiFunction: functionToRefresh,
      );
      throw ex;
    }, test: (ex) => ex is DioException).handleAPIException(
      handleAPIException: handleAPIException,
      onShowError: (msg) {
        onError?.call(msg);
      },
    );
  }
}
