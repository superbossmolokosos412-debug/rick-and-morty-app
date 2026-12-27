import 'package:rick_and_morty_app/core/error/app_exception.dart';

extension AppExceptionMessage on AppException {
  String toUiMessage() {
    return switch (this) {
      NetworkException() =>
        'Нет подключения к сети или истекло время ожидания. Проверьте интернет и повторите попытку.',
      NotFoundException() => 'Персонаж не найден.',
      ServerException(:final statusCode) => statusCode != null
          ? 'Ошибка сервера (код $statusCode). Попробуйте позже.'
          : 'Ошибка сервера. Попробуйте позже.',
      ParsingException() =>
        'Не удалось обработать ответ сервера. Попробуйте обновить позже.',
      CacheException() =>
        'Не удалось обратиться к локальному хранилищу избранного.',
    };
  }

  String toOfflineFallbackMessage() {
    return switch (this) {
      NetworkException() => 'Нет сети. Показана сохранённая копия.',
      NotFoundException() => 'Персонаж не найден.',
      ServerException() ||
      ParsingException() =>
        'Не удалось обновить. Показана сохранённая копия.',
      CacheException() =>
        'Ошибка локального хранилища. Показаны доступные данные.',
    };
  }
}
