import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../constants/api_constants.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();

  factory DioClient() => _instance;

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final apiKey = dotenv.env[ApiConstants.apiKeyEnvKey];
          if (apiKey != null && apiKey.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $apiKey';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (error, handler) {
          if (error.type == DioExceptionType.cancel) {
            return handler.reject(error);
          }
          final String errorMessage = _getErrorMessage(error);
          final customError = DioException(
            requestOptions: error.requestOptions,
            response: error.response,
            type: error.type,
            error: errorMessage,
          );
          return handler.reject(customError);
        },
      ),
    );
  }

  CancelToken? _currentCancelToken;

  void cancelRequests({String? reason}) {
    _currentCancelToken?.cancel(reason ?? 'Request cancelled');
    _currentCancelToken = CancelToken();
  }

  CancelToken getCancelToken() {
    _currentCancelToken ??= CancelToken();
    return _currentCancelToken!;
  }

  /// 根据 DioException 类型返回友好的错误信息
  String _getErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return '连接超时，请检查网络连接或稍后重试';
      case DioExceptionType.receiveTimeout:
        return '接收数据超时，服务器响应过慢';
      case DioExceptionType.sendTimeout:
        return '发送数据超时，请稍后重试';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode != null) {
          if (statusCode >= 500) {
            return '服务器内部错误 ($statusCode)，请稍后重试';
          } else if (statusCode == 401) {
            return '未授权访问，请检查API密钥';
          } else if (statusCode == 403) {
            return '访问被拒绝，权限不足';
          } else if (statusCode >= 400) {
            return '请求错误 ($statusCode)';
          }
        }
        return '服务器返回错误';
      case DioExceptionType.cancel:
        return '请求已取消';
      case DioExceptionType.unknown:
        final errorMessage = error.error?.toString() ?? '';
        if (errorMessage.contains('SocketException') ||
            errorMessage.contains('Connection refused') ||
            errorMessage.contains('Failed host lookup')) {
          return '网络连接失败，请检查网络连接';
        }
        return '网络异常，请检查网络连接或稍后重试';
      case DioExceptionType.badCertificate:
        return 'SSL证书验证失败';
      case DioExceptionType.connectionError:
        return '网络连接错误，请检查网络';
    }
  }

  late final Dio _dio;

  Dio get dio => _dio;

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
