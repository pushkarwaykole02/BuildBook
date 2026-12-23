import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';
import 'api_exception.dart';

const _kTokenKey = 'buildbook_jwt_token';

abstract class TokenStorage {
  Future<void> writeToken(String token);
  Future<String?> readToken();
  Future<void> deleteToken();
}

class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _kTokenKey, value: token);

  @override
  Future<String?> readToken() => _storage.read(key: _kTokenKey);

  @override
  Future<void> deleteToken() => _storage.delete(key: _kTokenKey);
}

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return SecureTokenStorage(ref.watch(secureStorageProvider));
});

/// True while a request is taking >3s or retrying during Render cold start.
final serverWakingProvider = StateProvider<bool>((ref) => false);

/// Incremented when an authenticated request gets HTTP 401 so AuthController logs out.
final unauthorizedEventProvider = StateProvider<int>((ref) => 0);

final dioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(apiBaseUrlProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 45),
      receiveTimeout: const Duration(seconds: 45),
      sendTimeout: const Duration(seconds: 30),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    _BuildBookInterceptor(dio: dio, tokenStorage: tokenStorage, ref: ref),
  );

  return dio;
});

class _BuildBookInterceptor extends Interceptor {
  _BuildBookInterceptor({
    required this.dio,
    required this.tokenStorage,
    required this.ref,
  });

  final Dio dio;
  final TokenStorage tokenStorage;
  final Ref ref;

  static const _wakeThreshold = Duration(seconds: 3);
  static const _maxColdStartRetries = 2;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isPublic =
        options.path.endsWith('/auth/login') ||
        options.path.endsWith('/health');

    if (!isPublic) {
      final token = await tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    // Track slow requests (e.g. Render cold start) and surface a friendly banner
    final timer = Timer(_wakeThreshold, () {
      ref.read(serverWakingProvider.notifier).state = true;
    });
    options.extra['_wakeTimer'] = timer;

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _cancelTimer(response.requestOptions);
    ref.read(serverWakingProvider.notifier).state = false;
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    _cancelTimer(err.requestOptions);

    final statusCode = err.response?.statusCode;
    final isLoginCall = err.requestOptions.path.endsWith('/auth/login');

    if (statusCode == 401 && !isLoginCall) {
      ref.read(serverWakingProvider.notifier).state = false;
      await tokenStorage.deleteToken();
      ref.read(unauthorizedEventProvider.notifier).state++;
      handler.next(err);
      return;
    }

    final retryCount = (err.requestOptions.extra['_retryCount'] as int?) ?? 0;
    final isColdStartError =
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        statusCode == 502 ||
        statusCode == 503 ||
        statusCode == 504;

    if (isColdStartError && retryCount < _maxColdStartRetries) {
      ref.read(serverWakingProvider.notifier).state = true;
      await Future<void>.delayed(Duration(seconds: 2 * (retryCount + 1)));

      final options = err.requestOptions;
      options.extra['_retryCount'] = retryCount + 1;
      try {
        final response = await dio.fetch<dynamic>(options);
        ref.read(serverWakingProvider.notifier).state = false;
        handler.resolve(response);
        return;
      } catch (retryErr) {
        if (retryErr is DioException) {
          ref.read(serverWakingProvider.notifier).state = false;
          handler.next(retryErr);
          return;
        }
      }
    }

    ref.read(serverWakingProvider.notifier).state = false;
    handler.next(err);
  }

  void _cancelTimer(RequestOptions options) {
    final timer = options.extra['_wakeTimer'];
    if (timer is Timer) {
      timer.cancel();
    }
  }
}

ApiException mapDioError(Object error) {
  if (error is ApiException) return error;
  if (error is DioException) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final errObj = data['error'];
      if (errObj is Map<String, dynamic>) {
        return ApiException(
          message: (errObj['message'] as String?) ?? 'Request failed',
          code: (errObj['code'] as String?) ?? 'API_ERROR',
          statusCode: statusCode,
        );
      }
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'NETWORK_ERROR',
        code: 'NETWORK_ERROR',
        statusCode: statusCode,
      );
    }
    return ApiException(
      message: error.message ?? 'Request failed',
      code: 'HTTP_${statusCode ?? 0}',
      statusCode: statusCode,
    );
  }
  return ApiException(message: error.toString());
}
