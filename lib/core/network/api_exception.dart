import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  factory ApiException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
        return const ApiException(
          message: 'Connection timed out. Please check your internet connection.',
        );
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'The server took too long to respond. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Unable to reach the server. Please check your network.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'The request was cancelled.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'A secure connection could not be established.',
        );
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String? serverMessage;
        if (data is Map<String, dynamic>) {
          final rawMessage = data['message'];
          if (rawMessage is String && rawMessage.trim().isNotEmpty) {
            serverMessage = rawMessage;
          }
        }
        return ApiException(
          message: serverMessage ??
              _defaultMessageForStatusCode(statusCode) ??
              'An unexpected server error occurred.',
          statusCode: statusCode,
        );
      case DioExceptionType.unknown:
        return ApiException(
          message: error.message ?? 'An unexpected network error occurred.',
        );
    }
  }

  final String message;
  final int? statusCode;

  static String? _defaultMessageForStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Your session has expired. Please sign in again.';
      case 403:
        return 'You do not have permission to perform this action.';
      case 404:
        return 'The requested resource was not found.';
      case 500:
      case 502:
      case 503:
        return 'The server encountered an error. Please try again later.';
      default:
        return null;
    }
  }

  @override
  String toString() =>
      statusCode != null ? 'ApiException($statusCode): $message' : 'ApiException: $message';
}
