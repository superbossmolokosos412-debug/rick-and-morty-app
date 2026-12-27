import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/repositories/favorites_repository.dart';

final class GetFavorites {
  const GetFavorites(this._repository);

  final FavoritesRepository _repository;

  Future<List<Character>> call() => _repository.getFavorites();
}
