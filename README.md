# Rick and Morty Characters (Вариант 3)

Flutter-приложение для просмотра, поиска и сохранения в избранное персонажей вселенной Rick and Morty.

## Стек

- **Flutter / Dart 3** (Material 3, edge-to-edge)
- **dio** — HTTP-клиент с `CancelToken` и `LogInterceptor` (без body/headers)
- **shared_preferences** (`SharedPreferencesAsync`) — локальное хранение избранного в виде JSON-снимков
- **bloc** + **flutter_bloc** + **bloc_concurrency** (`restartable`, `droppable`, `sequential`)
- **equatable** — сравнение сущностей, событий и состояний по значению
- **cached_network_image** — кэширование портретов с `memCacheWidth` / `memCacheHeight` и fallback

## Архитектура

Упрощённый **Clean Architecture (layer-first)** с жёстким направлением зависимостей:

```text
presentation  ───▶  domain  ◀───  data
      │                ▲            │
      └────────▶      core    ◀─────┘
```

- `lib/core/` — чистый Dart: константы, `sealed class AppException` (именованные параметры), `RequestCancelledException`.
- `lib/domain/` — чистый Dart (только `equatable`): чистые enum'ы `CharacterStatus` / `CharacterGender` (без парсинга API-строк), сущности `Character` / `CharactersPage`, интерфейсы репозиториев и 5 UseCases (`GetCharacters` нормализует `query` и валидирует `page >= 1`).
- `lib/data/` — чистый Dart + `dio` / `shared_preferences` (без `flutter/foundation.dart` и UI-строк): `DioClient`, `throwMappedDioException` (возвращает `Never`), `CharacterModel` с безопасными парсерами полей и `encode`/`decode`, `CharacterRemoteDataSource` (`CancelToken`, строгая проверка JSON-404 и не-Map HTTP 200), `FavoritesLocalDataSource` (`SharedPreferencesAsync`, пропуск битых записей, пропуск лишней записи при удалении).
- `lib/presentation/` — Material 3 тема (`ThemeExtension<StatusColors>`), локализованное форматирование, 3 независимых BLoC (`CharactersBloc`, `CharacterDetailBloc`, `FavoritesBloc`), глобальный `FavoritesErrorSnackbars` для всех 3 экранов, контроль видимой вкладки `visibleTab` для Undo-`SnackBar`.
- `lib/app.dart` и `lib/main.dart` — Composition Root (регистрирует репозитории и UseCases по интерфейсам).

## Запуск

1. Если проект запускается впервые без сгенерированных нативных папок:
   ```bash
   flutter create . --platforms=android,ios
   ```
   (убедитесь, что `android/app/src/main/AndroidManifest.xml` содержит `<uses-permission android:name="android.permission.INTERNET" />`).
2. Установите зависимости:
   ```bash
   flutter pub get
   ```
3. Проверки и тесты:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
4. Запуск приложения:
   ```bash
   flutter run
   flutter run --release
   ```

## Скриншоты

См. `screenshots/README.md`:
- `screenshots/01_characters_list.png`
- `screenshots/02_search_results.png`
- `screenshots/03_character_detail.png`
- `screenshots/04_favorites.png`

## Trade-offs

1. **Layer-first вместо feature-first.** В корне `lib/` сразу видны слои `core / domain / data / presentation` — для приложения из 3 экранов это прозрачнее при ревью.
2. **Без `go_router`, `get_it`, `freezed`, `json_serializable`, `dartz`, `rxdart`, `stream_transform`.** Навигация закрывается `Navigator` + `IndexedStack`, DI — `RepositoryProvider`, неизменяемые классы — `Equatable` + `copyWith` со sentinel, conditional debounce — `Stream.distinct` + `restartable()` + `Future<void>.delayed` с `emit.isDone`.
3. **Snapshot избранного без write-through.** Полный JSON-снимок (`favorite_characters_v1`) даёт мгновенную офлайн-работу избранного и fallback в деталях. При открытии деталей всегда выполняется свежий `GET /character/{id}`.
4. **`NotFoundException` в деталях закрывает `previewCharacter`.** При явном HTTP 404 на `/character/{id}` показывается `ErrorStateView` («Персонаж не найден»), а не устаревшая копия.
5. **Асинхронное чтение `SharedPreferencesAsync`.** На самом первом кадре до завершения `FavoritesStarted` сердечки могут кратко сменить состояние — особенность `SharedPreferencesAsync` by design, без блокировки `main()`.
