class ServerException implements Exception {
  final String message;
  final String? code;
  const ServerException({required this.message, this.code});

  @override
  String toString() {
    return message;
  }
}

class NetworkException implements Exception {
  final String message;
  const NetworkException({required this.message});
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});
}

class UnauthorizedException implements Exception {
  final String message;
  const UnauthorizedException({required this.message});
}
