sealed class AppException implements Exception {
  const AppException({
    this.statusCode,
    this.technicalMessage,
  });

  final int? statusCode;
  final String? technicalMessage;

  @override
  String toString() {
    final codePart = statusCode != null ? 'statusCode: $statusCode, ' : '';
    final messagePart = technicalMessage ?? 'no details';
    return '$runtimeType($codePart$messagePart)';
  }
}

final class NetworkException extends AppException {
  const NetworkException({
    super.statusCode,
    super.technicalMessage,
  });
}

final class NotFoundException extends AppException {
  const NotFoundException({
    super.statusCode = 404,
    super.technicalMessage,
  });
}

final class ServerException extends AppException {
  const ServerException({
    super.statusCode,
    super.technicalMessage,
  });
}

final class ParsingException extends AppException {
  const ParsingException({
    super.statusCode,
    super.technicalMessage,
  });
}

final class CacheException extends AppException {
  const CacheException({
    super.technicalMessage,
  });
}
