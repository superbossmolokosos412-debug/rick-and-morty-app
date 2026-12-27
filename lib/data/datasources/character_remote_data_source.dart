import 'package:dio/dio.dart';
import 'package:rick_and_morty_app/core/constants/api_constants.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/data/error/dio_exception_mapper.dart';
import 'package:rick_and_morty_app/data/models/character_model.dart';
import 'package:rick_and_morty_app/data/models/characters_page_model.dart';

abstract interface class CharacterRemoteDataSource {
  Future<CharactersPageModel> fetchCharacters({
    required int page,
    String? name,
  });

  Future<CharacterModel> fetchCharacterById(int id);
}

final class CharacterRemoteDataSourceImpl implements CharacterRemoteDataSource {
  CharacterRemoteDataSourceImpl(this._dio);

  final Dio _dio;
  CancelToken? _listCancelToken;

  @override
  Future<CharactersPageModel> fetchCharacters({
    required int page,
    String? name,
  }) async {
    CancelToken? requestCancelToken;
    if (page == 1) {
      _listCancelToken?.cancel('Superseded by newer page 1 request');
      requestCancelToken = CancelToken();
      _listCancelToken = requestCancelToken;
    }

    final hasName = name != null && name.isNotEmpty;
    final queryParameters = <String, Object?>{
      'page': page,
      if (hasName) 'name': name,
    };

    try {
      final response = await _dio.get<dynamic>(
        ApiConstants.charactersPath,
        queryParameters: queryParameters,
        cancelToken: requestCancelToken,
      );

      final Object? data = response.data;
      if (data is! Map<String, dynamic>) {
        throw ParsingException(
          statusCode: response.statusCode,
          technicalMessage: 'Expected JSON object for characters list.',
        );
      }

      return CharactersPageModel.fromJson(data, currentPage: page);
    } on DioException catch (error) {
      final fallback = _resolveNotFoundFallback(
        error,
        page: page,
        hasName: hasName,
      );
      if (fallback != null) {
        return fallback;
      }
      throwMappedDioException(error);
    }
  }

  @override
  Future<CharacterModel> fetchCharacterById(int id) async {
    try {
      final response = await _dio.get<dynamic>(
        '${ApiConstants.charactersPath}/$id',
      );

      final Object? data = response.data;
      if (data is! Map<String, dynamic>) {
        throw ParsingException(
          statusCode: response.statusCode,
          technicalMessage: 'Expected JSON object for character detail.',
        );
      }

      return CharacterModel.fromJson(data);
    } on DioException catch (error) {
      throwMappedDioException(error);
    }
  }

  CharactersPageModel? _resolveNotFoundFallback(
    DioException error, {
    required int page,
    required bool hasName,
  }) {
    if (error.response?.statusCode != 404) {
      return null;
    }

    final Object? body = error.response?.data;
    final isJsonApiError =
        body is Map<String, dynamic> && body['error'] is String;
    if (!isJsonApiError) {
      return null;
    }

    if (page == 1 && hasName) {
      return const CharactersPageModel.empty();
    }

    if (page > 1) {
      return CharactersPageModel.empty(
        currentPage: page,
        totalPages: page - 1,
      );
    }

    return null;
  }
}
