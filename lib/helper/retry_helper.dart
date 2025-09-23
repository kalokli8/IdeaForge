/// Utility class for handling retry operations
class RetryHelper {
  /// Execute a function with retry logic
  static Future<T> retry<T>(
    Future<T> Function() operation, {
    int maxAttempts = 3,
    Duration? initialDelay,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempt = 0;
    Duration delay = initialDelay ?? const Duration(seconds: 1);

    while (attempt < maxAttempts) {
      try {
        return await operation();
      } catch (error) {
        attempt++;

        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(error)) {
          rethrow;
        }

        // If this is the last attempt, rethrow the error
        if (attempt >= maxAttempts) {
          rethrow;
        }

        // Wait before retrying
        await Future.delayed(delay);

        // Exponential backoff
        delay = Duration(seconds: (delay.inSeconds * 2).clamp(1, 16));
      }
    }

    throw Exception('Retry failed after $maxAttempts attempts');
  }

  /// Default retry condition for network operations
  static bool defaultRetryCondition(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('timeout') ||
        errorString.contains('connection') ||
        errorString.contains('network') ||
        errorString.contains('socket') ||
        errorString.contains('temporary');
  }
}
