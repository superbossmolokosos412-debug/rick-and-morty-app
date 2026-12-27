import 'package:rick_and_morty_app/data/datasources/favorites_local_data_source.dart';
import 'package:rick_and_morty_app/data/models/character_model.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/repositories/favorites_repository.dart';

final class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._localDataSource);

  final FavoritesLocalDataSource _localDataSource;

  @override
  Future<List<Character>> getFavorites() async {
    final models = await _localDataSource.getFavorites();
    return models
        .map((CharacterModel model) => model.toEntity())
        .toList(growable: false);
  }

  @override
  Future<void> addFavorite(Character character) {
    return _localDataSource.addFavorite(CharacterModel.fromEntity(character));
  }

  @override
  Future<void> removeFavorite(int id) {
    return _localDataSource.removeFavorite(id);
  }
}
