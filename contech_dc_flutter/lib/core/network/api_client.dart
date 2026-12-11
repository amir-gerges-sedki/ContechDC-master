import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../error/exceptions.dart';

class ApiClient {
  final SharedPreferences _prefs;
  late final Dio dio;

  ApiClient(this._prefs) {
    final customUrl = _prefs.getString(ApiConstants.customBaseUrlKey);
    final baseUrl = (customUrl != null && customUrl.trim().isNotEmpty)
        ? customUrl.trim()
        : ApiConstants.defaultBaseUrl;

    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.extra['withCredentials'] = true;
          final token = _prefs.getString(ApiConstants.sessionKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            options.headers['Cookie'] = 'contech_session=$token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          final statusCode = error.response?.statusCode;
          String errorMessage = 'Unexpected server response';

          if (error.response?.data is Map) {
            final data = error.response!.data as Map;
            if (data.containsKey('error')) {
              errorMessage = data['error'].toString();
            } else if (data.containsKey('message')) {
              errorMessage = data['message'].toString();
            }
          } else if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.connectionError) {
            errorMessage = 'Cannot reach Contech server at ${dio.options.baseUrl}. Please ensure the backend is running.';
          }

          if (statusCode == 401) {
            return handler.reject(
              DioException(
                requestOptions: error.requestOptions,
                response: error.response,
                error: UnauthorizedException(message: errorMessage),
                type: error.type,
              ),
            );
          }

          return handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              error: ServerException(message: errorMessage, statusCode: statusCode),
              type: error.type,
            ),
          );
        },
      ),
    );
  }

  void updateBaseUrl(String newUrl) {
    dio.options.baseUrl = newUrl;
    _prefs.setString(ApiConstants.customBaseUrlKey, newUrl);
  }

  String get currentBaseUrl => dio.options.baseUrl;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  Never _handleDioException(DioException e) {
    if (e.error is UnauthorizedException) {
      throw e.error as UnauthorizedException;
    }
    if (e.error is ServerException) {
      throw e.error as ServerException;
    }
    throw ServerException(
      message: e.message ?? 'Network connection error',
      statusCode: e.response?.statusCode,
    );
  }
}
