import 'package:http/http.dart' as http;

/// Custom exception classes for better error handling
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;

  const ApiException(this.message, {this.statusCode, this.errorCode});

  @override
  String toString() => 'ApiException: $message';
}

class NetworkException implements Exception {
  final String message;

  const NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}

class ValidationException implements Exception {
  final String message;

  const ValidationException(this.message);

  @override
  String toString() => 'ValidationException: $message';
}

/// Error handling utility class
class ErrorHandler {
  /// Handle API errors with specific error messages
  static String handleApiError(dynamic error, {String? context}) {
    if (error is ApiException) {
      return _getApiErrorMessage(error);
    }

    if (error is NetworkException) {
      return _getNetworkErrorMessage(error);
    }

    if (error is ValidationException) {
      return error.message;
    }

    // Handle HTTP errors
    if (error is http.ClientException) {
      return 'Network connection failed. Please check your internet connection.';
    }

    // Handle timeout errors
    if (error.toString().contains('TimeoutException')) {
      return 'Request timed out. Please try again.';
    }

    // Handle specific API errors
    if (error.toString().contains('API key')) {
      return 'Invalid API key. Please check your configuration.';
    }

    if (error.toString().contains('quota') ||
        error.toString().contains('limit')) {
      return 'API quota exceeded. Please try again later.';
    }

    if (error.toString().contains('permission') ||
        error.toString().contains('unauthorized')) {
      return 'Permission denied. Please check your API access.';
    }

    // Generic error message
    return 'An unexpected error occurred. Please try again.';
  }

  /// Get specific API error messages
  static String _getApiErrorMessage(ApiException error) {
    switch (error.statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Authentication failed. Please check your API key.';
      case 403:
        return 'Access forbidden. Please check your permissions.';
      case 404:
        return 'Service not found. Please try again later.';
      case 429:
        return 'Too many requests. Please wait a moment and try again.';
      case 500:
        return 'Server error. Please try again later.';
      case 503:
        return 'Service temporarily unavailable. Please try again later.';
      default:
        return error.message.isNotEmpty ? error.message : 'API request failed.';
    }
  }

  /// Get network error messages
  static String _getNetworkErrorMessage(NetworkException error) {
    if (error.message.contains('connection')) {
      return 'No internet connection. Please check your network settings.';
    }
    if (error.message.contains('timeout')) {
      return 'Connection timeout. Please try again.';
    }
    return error.message;
  }

  /// Validate input parameters
  static void validateInput(String? input, String fieldName) {
    if (input == null || input.trim().isEmpty) {
      throw ValidationException('$fieldName cannot be empty.');
    }
    if (input.trim().length < 2) {
      throw ValidationException(
          '$fieldName must be at least 2 characters long.');
    }
    if (input.trim().length > 1000) {
      throw ValidationException(
          '$fieldName must be less than 1000 characters.');
    }
  }

  /// Check if error is retryable
  static bool isRetryable(dynamic error) {
    if (error is NetworkException) return true;
    if (error is http.ClientException) return true;
    if (error.toString().contains('timeout')) return true;
    if (error.toString().contains('connection')) return true;
    return false;
  }

  /// Get retry delay based on error type
  static Duration getRetryDelay(int attempt) {
    // Exponential backoff: 1s, 2s, 4s, 8s, 16s
    return Duration(seconds: (1 << (attempt - 1)).clamp(1, 16));
  }
}
