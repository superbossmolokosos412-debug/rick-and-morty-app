import 'package:rick_and_morty_app/data/datasources/character_remote_data_source.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/entities/characters_page.dart';
import 'package:rick_and_morty_app/domain/repositories/character_repository.dart';

final class CharacterRepositoryImpl implements CharacterRepository {
  const CharacterRepositoryImpl(this._remoteDataSource);

  final CharacterRemoteDataSource _remoteDataSource;

  @override
  Future<CharactersPage> getCharacters({
    required int page,
    String? name,
  }) async {
    final pageModel = await _remoteDataSource.fetchCharacters(
      page: page,
      name: name,
    );
    return pageModel.toEntity();
  }

  @override
  Future<Character> getCharacterById(int id) async {
    final model = await _remoteDataSource.fetchCharacterById(id);
    return model.toEntity();
  }
}
