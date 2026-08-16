/// Exceptions thrown by data layer — caught by repositories and mapped to Failures.

class ServerException implements Exception {
  final String message;
  final int? statusCode;
  final String? endpoint;

  const ServerException({
    required this.message,
    this.statusCode,
    this.endpoint,
  });

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class UnauthorizedException implements Exception {
  final String message;

  const UnauthorizedException({this.message = 'Unauthorized'});

  @override
  String toString() => 'UnauthorizedException: $message';
}

class CacheException implements Exception {
  final String message;
  final String? key;

  const CacheException({required this.message, this.key});

  @override
  String toString() => 'CacheException: $message (key: $key)';
}

class NetworkException implements Exception {
  final String message;
  final bool isTimeout;

  const NetworkException({
    required this.message,
    this.isTimeout = false,
  });

  @override
  String toString() => 'NetworkException: $message (timeout: $isTimeout)';
}
