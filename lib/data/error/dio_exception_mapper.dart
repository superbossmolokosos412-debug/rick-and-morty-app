import 'package:dio/dio.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/core/error/request_cancelled_exception.dart';

Never throwMappedDioException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.cancel:
      throw RequestCancelledException(exception.message);
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      throw NetworkException(
        statusCode: exception.response?.statusCode,
        technicalMessage: exception.message,
      );
    case DioExceptionType.badResponse:
      final statusCode = exception.response?.statusCode;
      if (statusCode == 404) {
        throw NotFoundException(
          statusCode: statusCode,
          technicalMessage: exception.message,
        );
      }
      throw ServerException(
        statusCode: statusCode,
        technicalMessage: exception.message,
      );
  }
}
