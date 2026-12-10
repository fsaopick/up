import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'config.dart';
import 'api_exceptions.dart';
import '../auth/token_store.dart';

Dio buildDio([TokenStore? tokens]) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
      validateStatus: (s) => s != null && s < 500,
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (o, h) {
        if (tokens?.token != null) {
          o.headers['Authorization'] = 'Bearer ${tokens!.token}';
        }
        if (kDebugMode) debugPrint('[API] ${o.method} ${o.uri}');
        h.next(o);
      },
      onResponse: (r, h) {
        final status = r.statusCode ?? 0;
        if (status >= 400) {
          h.reject(
            DioException(
              requestOptions: r.requestOptions,
              response: r,
              type: DioExceptionType.badResponse,
              error: mapHttpError(status, r.data),
            ),
            true,
          );
        } else {
          if (kDebugMode) {
            debugPrint('[API] ${r.statusCode} ${r.requestOptions.uri}');
          }
          h.next(r);
        }
      },
      onError: (e, h) {
        if (e.response?.statusCode == 401 &&
            !e.requestOptions.path.contains('/auth/') &&
            tokens?.refresh != null) {
          tokens!.refresh!().then((ok) async {
            if (!ok) {
              h.next(e);
              return;
            }
            final options = e.requestOptions;
            options.headers['Authorization'] = 'Bearer ${tokens.token}';
            try {
              h.resolve(await dio.fetch(options));
            } catch (_) {
              h.next(e);
            }
          });
          return;
        }
        if (kDebugMode) {
          debugPrint('[API] сбой ${e.requestOptions.uri}: ${e.type}');
        }
        h.next(e);
      },
    ),
  );
  return dio;
}
