import 'package:dio/dio.dart';
import 'package:rick_and_morty_app/core/constants/api_constants.dart';

abstract final class DioClient {
  static Dio create({required bool enableLogging}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
      ),
    );

    if (enableLogging) {
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          error: true,
        ),
      );
    }

    return dio;
  }
}
