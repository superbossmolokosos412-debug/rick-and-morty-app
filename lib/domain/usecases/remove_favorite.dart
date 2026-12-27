import 'package:rick_and_morty_app/domain/repositories/favorites_repository.dart';

final class RemoveFavorite {
  const RemoveFavorite(this._repository);

  final FavoritesRepository _repository;

  Future<void> call(int id) => _repository.removeFavorite(id);
}
