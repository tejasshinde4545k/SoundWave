import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:soundwave/movies/core/config/cinestream_config.dart';
import 'package:soundwave/movies/core/errors/cinestream_exceptions.dart';
import 'package:soundwave/movies/core/network/cache_manager.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';

/// Centralized Dio API Client for CineStream.
class ApiClient {
  ApiClient({
    Dio? dio,
    TmdbCache? cache,
    String? baseUrl,
    String? apiKey,
  })  : _dio = dio ?? Dio(),
        _cache = cache ?? PersistentTmdbCache(),
        _baseUrl = baseUrl ?? CineStreamConfig.tmdbBaseUrl,
        _apiKey = apiKey ?? CineStreamConfig.tmdbApiKey {
    _initDio();
  }

  final Dio _dio;
  final TmdbCache _cache;
  final String _baseUrl;
  final String _apiKey;

  TmdbCache get cache => _cache;
  Dio get dio => _dio;

  void _initDio() {
    _dio.options = BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: CineStreamConfig.connectTimeout,
      receiveTimeout: CineStreamConfig.receiveTimeout,
      sendTimeout: CineStreamConfig.sendTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );

    // Request/Response & Logging interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Validate API Key
          if (_apiKey.trim().isEmpty) {
            return handler.reject(
              DioException(
                requestOptions: options,
                error: const TmdbAuthException(
                  'TMDB_API_KEY is missing. Please run Flutter with '
                  '--dart-define=TMDB_API_KEY=your_key.',
                ),
              ),
            );
          }

          // Inject common query parameters
          options.queryParameters = {
            'api_key': _apiKey,
            'language': CineStreamConfig.defaultLanguage,
            ...options.queryParameters,
          };

          if (kDebugMode) {
            debugPrint('[CineStream Dio] -> ${options.method} ${CineStreamUtils.sanitizeUri(options.uri)}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            debugPrint('[CineStream Dio] <- ${response.statusCode} ${CineStreamUtils.sanitizeUri(response.requestOptions.uri)}');
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          if (kDebugMode) {
            final sanitizedUrl = CineStreamUtils.sanitizeUri(error.requestOptions.uri);
            debugPrint('[CineStream Dio] ERROR: ${error.message} on $sanitizedUrl');
          }
          // Wrap DioException in typed TmdbException
          final tmdbException = error.error is CineStreamException
              ? error.error as CineStreamException
              : TmdbException.fromDioException(error);

          return handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: error.type,
              error: tmdbException,
            ),
          );
        },
      ),
    );
  }

  /// Performs a cached or fresh GET request.
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool useCache = true,
    Duration? cacheTtl,
  }) async {
    // Generate cache key based on path and sorted query params
    final sortedParams = queryParameters != null
        ? (Map.fromEntries(
            queryParameters.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
          ))
        : null;
    final cacheKey = '$path?${jsonEncode(sortedParams ?? {})}';

    if (useCache) {
      final cached = await _cache.get(cacheKey);
      if (cached != null) {
        if (kDebugMode) {
          debugPrint('[CineStream Cache] HIT for $cacheKey');
        }
        return cached;
      }
    }

    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      final data = response.data;
      if (useCache && data != null) {
        await _cache.set(cacheKey, data, ttl: cacheTtl);
      }
      return data;
    } on DioException catch (dioErr) {
      // Offline fallback: Check if expired or stale cached data exists for offline presentation
      if (useCache) {
        final fallback = await _cache.get(cacheKey, allowExpired: true);
        if (fallback != null) {
          if (kDebugMode) {
            debugPrint('[CineStream Cache] OFFLINE STALE HIT for $cacheKey');
          }
          return fallback;
        }
      }
      if (dioErr.error is CineStreamException) {
        throw dioErr.error as CineStreamException;
      }
      throw TmdbException.fromDioException(dioErr);
    } catch (e) {
      if (e is CineStreamException) rethrow;
      throw TmdbException(e.toString());
    }
  }

  void dispose() {
    _dio.close();
  }
}
