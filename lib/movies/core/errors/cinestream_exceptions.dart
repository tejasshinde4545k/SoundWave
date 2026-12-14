import 'package:dio/dio.dart';

/// Base exception for all CineStream errors.
abstract class CineStreamException implements Exception {
  const CineStreamException(this.message, {this.details});

  final String message;
  final dynamic details;

  @override
  String toString() => '$runtimeType: $message${details != null ? ' (details: $details)' : ''}';
}

/// Generic TMDB API exception.
class TmdbException extends CineStreamException {
  const TmdbException(
    super.message, {
    this.statusCode,
    super.details,
  });

  factory TmdbException.fromDioException(DioException dioException) {
    final response = dioException.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    var message = 'Network communication error';
    if (data is Map && data['status_message'] is String) {
      message = data['status_message'] as String;
    } else if (dioException.message != null && dioException.message!.isNotEmpty) {
      message = dioException.message!;
    }

    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TmdbTimeoutException('Connection to TMDB timed out.', statusCode: statusCode, details: data);
      case DioExceptionType.badResponse:
        if (statusCode == 401) {
          return TmdbAuthException('Invalid or missing TMDB API key.', statusCode: statusCode, details: data);
        } else if (statusCode == 404) {
          return TmdbNotFoundException('Requested TMDB resource was not found.', statusCode: statusCode, details: data);
        } else if (statusCode == 429) {
          return TmdbRateLimitException('TMDB rate limit exceeded. Please try again shortly.', statusCode: statusCode, details: data);
        } else if (statusCode != null && statusCode >= 500) {
          return TmdbServerException('TMDB server error ($statusCode): $message', statusCode: statusCode, details: data);
        }
        return TmdbException(message, statusCode: statusCode, details: data);
      case DioExceptionType.cancel:
        return const TmdbRequestCancelledException('Request was cancelled.');
      case DioExceptionType.connectionError:
        return TmdbNetworkException('No internet connection or failed to connect to TMDB.', details: dioException.error);
      case DioExceptionType.badCertificate:
        return const TmdbSecurityException('SSL certificate validation failed.');
      case DioExceptionType.unknown:
      default:
        return TmdbException(message, statusCode: statusCode, details: data);
    }
  }

  final int? statusCode;
}

/// Thrown when TMDB API credentials are empty or invalid.
class TmdbAuthException extends TmdbException {
  const TmdbAuthException(super.message, {super.statusCode, super.details});
}

/// Thrown when network connection is unavailable or drops.
class TmdbNetworkException extends TmdbException {
  const TmdbNetworkException(super.message, {super.statusCode, super.details});
}

/// Thrown when request times out.
class TmdbTimeoutException extends TmdbException {
  const TmdbTimeoutException(super.message, {super.statusCode, super.details});
}

/// Thrown when a resource (e.g. movie id) is not found.
class TmdbNotFoundException extends TmdbException {
  const TmdbNotFoundException(super.message, {super.statusCode, super.details});
}

/// Thrown when TMDB rate limits requests.
class TmdbRateLimitException extends TmdbException {
  const TmdbRateLimitException(super.message, {super.statusCode, super.details});
}

/// Thrown when TMDB server returns 5xx error.
class TmdbServerException extends TmdbException {
  const TmdbServerException(super.message, {super.statusCode, super.details});
}

/// Thrown when a TMDB request is cancelled.
class TmdbRequestCancelledException extends TmdbException {
  const TmdbRequestCancelledException(super.message, {super.statusCode, super.details});
}

/// Thrown when SSL/Security certificate fails.
class TmdbSecurityException extends TmdbException {
  const TmdbSecurityException(super.message, {super.statusCode, super.details});
}

/// Thrown when JSON response decoding fails or unexpected payload schema received.
class TmdbParseException extends TmdbException {
  const TmdbParseException(super.message, {super.statusCode, super.details});
}
