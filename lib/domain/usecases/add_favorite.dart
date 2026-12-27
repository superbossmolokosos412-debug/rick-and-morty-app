import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/repositories/favorites_repository.dart';

final class AddFavorite {
  const AddFavorite(this._repository);

  final FavoritesRepository _repository;

  Future<void> call(Character character) => _repository.addFavorite(character);
}
