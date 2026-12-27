import 'package:rick_and_morty_app/domain/entities/character.dart';

abstract interface class FavoritesRepository {
  Future<List<Character>> getFavorites();

  Future<void> addFavorite(Character character);

  Future<void> removeFavorite(int id);
}
