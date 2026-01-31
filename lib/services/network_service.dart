import 'package:dio/dio.dart';
import 'package:todo/core/constants/api_constants.dart';

import '../core/constants/helper.dart';
import '../core/errors/network_exception.dart';
import '../services/secure_storage_service.dart';

class NetworkService {
  late final Dio _dio;
  final SecureStorageService _secureStorage;

  NetworkService({SecureStorageService? secureStorage})
      : _secureStorage = secureStorage ?? SecureStorageService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
      ),
    );

    _addInterceptors();
  }

  // =========================
  // INTERCEPTORS
  // =========================
  void _addInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
      ),
    );
  }

  // =========================
  // REQUEST INTERCEPTOR
  // =========================
  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.getAccessToken();

    // ⛔ Không có token
    if (token == null || token.isEmpty) {
      handler.next(options);
      return;
    }

    // ⛔ Token hết hạn → chặn request luôn
    if (TokenUtils.isExpired(token)) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: 'TOKEN_EXPIRED',
        ),
      );
      return;
    }

    // ✅ Token hợp lệ
    options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  // =========================
  // ERROR INTERCEPTOR
  // =========================
  void _onError(DioException error, ErrorInterceptorHandler handler) async {
    // 🔥 Backend trả 401 → logout
    if (error.response?.statusCode == 401 ||
        error.error == 'TOKEN_EXPIRED') {
      await _secureStorage.clearAll();
    }

    handler.reject(error);
  }

  // =========================
  // HTTP METHODS
  // =========================
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> post(
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
    bool isMultipart = false,
  }) async {
    try {
      return await _dio.post(
        path,
        queryParameters: queryParameters,
        data: data,
        options: isMultipart
            ? Options(contentType: 'multipart/form-data')
            : null,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================
  // ERROR PARSER
  // =========================
  NetworkException _handleDioError(DioException e) {
    if (e.error == 'TOKEN_EXPIRED') {
      return NetworkException(
        message: 'The login session has expired.',
        statusCode: 401,
      );
    }

    if (e.response != null) {
      final data = e.response?.data;

      final message = data is Map && data['message'] != null
          ? data['message'].toString()
          : 'Request failed';

      return NetworkException(
        message: message,
        statusCode: e.response?.statusCode,
      );
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return NetworkException(message: 'Connection timeout');
    }

    if (e.type == DioExceptionType.unknown) {
      return NetworkException(message: 'No internet connection');
    }

    return NetworkException(message: 'Unexpected error');
  }
}
