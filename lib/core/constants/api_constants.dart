abstract final class ApiConstants {
  static const String baseUrl = 'https://rickandmortyapi.com/api';
  static const String charactersPath = '/character';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
