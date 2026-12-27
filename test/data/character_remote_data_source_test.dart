import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/data/datasources/character_remote_data_source.dart';

typedef _StubHandler = ResponseBody Function(RequestOptions options);

final class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _StubHandler _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }
}

Dio _createDio(_StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api'));
  dio.httpClientAdapter = _FakeHttpClientAdapter(handler);
  return dio;
}

ResponseBody _jsonBody(Object? payload, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(payload),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

ResponseBody _htmlBody(int statusCode) {
  return ResponseBody.fromString(
    '<html><body>Error</body></html>',
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.textPlainContentType],
    },
  );
}

void main() {
  test('omits empty name from queryParameters', () async {
    final captured = <RequestOptions>[];
    final dio = _createDio((RequestOptions options) {
      captured.add(options);
      return _jsonBody(<String, dynamic>{
        'info': <String, dynamic>{'pages': 1, 'next': null, 'prev': null},
        'results': const <dynamic>[],
      }, 200);
    });
    final dataSource = CharacterRemoteDataSourceImpl(dio);

    await dataSource.fetchCharacters(page: 1, name: '');
    expect(captured.single.queryParameters.containsKey('name'), isFalse);
  });

  test('returns empty page on JSON 404 for search query on page 1', () async {
    final dio = _createDio(
      (RequestOptions _) =>
          _jsonBody(<String, dynamic>{'error': 'There is nothing here'}, 404),
    );
    final dataSource = CharacterRemoteDataSourceImpl(dio);

    final page = await dataSource.fetchCharacters(page: 1, name: 'zzzzz');
    expect(page.items, isEmpty);
    expect(page.currentPage, 1);
    expect(page.totalPages, 0);
    expect(page.hasNextPage, isFalse);
  });

  test('does not mask HTML 404 on page 1 or page > 1', () async {
    final dio = _createDio((RequestOptions _) => _htmlBody(404));
    final dataSource = CharacterRemoteDataSourceImpl(dio);

    await expectLater(
      dataSource.fetchCharacters(page: 1, name: 'rick'),
      throwsA(isA<NotFoundException>()),
    );
    await expectLater(
      dataSource.fetchCharacters(page: 2),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('treats JSON 404 on page > 1 as end of list', () async {
    final dio = _createDio(
      (RequestOptions _) =>
          _jsonBody(<String, dynamic>{'error': 'There is nothing here'}, 404),
    );
    final dataSource = CharacterRemoteDataSourceImpl(dio);

    final page = await dataSource.fetchCharacters(page: 3);
    expect(page.items, isEmpty);
    expect(page.currentPage, 3);
    expect(page.totalPages, 2);
    expect(page.hasNextPage, isFalse);
  });

  test('throws NotFoundException on 404 for character detail', () async {
    final dio = _createDio(
      (RequestOptions _) =>
          _jsonBody(<String, dynamic>{'error': 'Character not found'}, 404),
    );
    final dataSource = CharacterRemoteDataSourceImpl(dio);

    await expectLater(
      dataSource.fetchCharacterById(999999),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('throws ParsingException on non-Map HTTP 200 HTML response', () async {
    final dio = _createDio((RequestOptions _) => _htmlBody(200));
    final dataSource = CharacterRemoteDataSourceImpl(dio);

    await expectLater(
      dataSource.fetchCharacters(page: 1),
      throwsA(isA<ParsingException>()),
    );
  });

  test('throws ParsingException on corrupted element in results', () async {
    final dio = _createDio(
      (RequestOptions _) => _jsonBody(<String, dynamic>{
        'info': <String, dynamic>{'pages': 1, 'next': null},
        'results': <dynamic>['not-an-object'],
      }, 200),
    );
    final dataSource = CharacterRemoteDataSourceImpl(dio);

    await expectLater(
      dataSource.fetchCharacters(page: 1),
      throwsA(isA<ParsingException>()),
    );
  });
}
