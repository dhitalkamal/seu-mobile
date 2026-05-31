import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/auth/token_storage.dart';
import 'package:mobile/core/env/env.dart';
import 'package:mobile/core/error/api_exception.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';

/// Provides a singleton Dio instance wired with auth + refresh interceptors.
final apiClientProvider = Provider<Dio>((ref) => _buildClient(ref));

Dio _buildClient(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // log requests for debugging
  dio.interceptors.add(LogInterceptor(
    requestBody: false,
    responseBody: false,
    error: true,
    logPrint: (msg) => print('[API] $msg'),
  ));

  // attach Bearer token to every request
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // attempt silent token refresh
          final refreshToken = await TokenStorage.getRefreshToken();
          if (refreshToken == null) {
            handler.next(error);
            return;
          }

          try {
            final refreshDio = Dio();
            final res = await refreshDio.post(
              '${Env.apiBaseUrl}/iam/api/v1/auth/token/refresh/',
              data: {'refresh': refreshToken},
            );
            final newAccess = res.data['access'] as String;
            final newRefresh = (res.data['refresh'] as String?) ?? refreshToken;
            await TokenStorage.save(newAccess, newRefresh);

            // retry original request with new token
            final opts = error.requestOptions
              ..headers['Authorization'] = 'Bearer $newAccess';
            final retryResponse = await dio.fetch(opts);
            handler.resolve(retryResponse);
          } catch (_) {
            // refresh failed - clear stored tokens and force the user to login
            await TokenStorage.clear();
            ref.read(authProvider.notifier).clearSession();
            handler.next(error);
          }
        } else {
          handler.next(error);
        }
      },
    ),
  );

  return dio;
}

/// Parses the IAM envelope and throws [ApiException] on error.
T parseEnvelope<T>(
  Map<String, dynamic> json,
  T Function(Map<String, dynamic>) fromData,
) {
  final error = json['error'];
  if (error != null) {
    throw ApiException(
      (error as Map<String, dynamic>)['message'] as String? ?? 'Unknown error',
      code: error['code'] as String?,
    );
  }
  return fromData(json['data'] as Map<String, dynamic>);
}

/// Extracts the inner data map and throws [ApiException] on API-level error.
Map<String, dynamic> unwrapData(Map<String, dynamic> json) {
  final error = json['error'];
  if (error != null && error is Map) {
    throw ApiException(
      (error['message'] as String?) ?? 'Unknown error',
      code: error['code'] as String?,
    );
  }
  return json['data'] as Map<String, dynamic>;
}

/// Throws an [ApiException] from a Dio error, extracting the API message when available.
Never throwApiException(DioException e) {
  final data = e.response?.data;
  if (data is Map) {
    final err = data['error'];
    if (err is Map) {
      throw ApiException(
        (err['message'] as String?) ?? '',
        code: err['code'] as String?,
        statusCode: e.response?.statusCode,
      );
    }
  }
  // skip Dio's verbose message - ApiException generates a friendly one from the status code
  throw ApiException('', statusCode: e.response?.statusCode);
}
