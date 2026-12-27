import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/entities/character_gender.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';
import 'package:rick_and_morty_app/domain/repositories/favorites_repository.dart';
import 'package:rick_and_morty_app/domain/usecases/add_favorite.dart';
import 'package:rick_and_morty_app/domain/usecases/get_favorites.dart';
import 'package:rick_and_morty_app/domain/usecases/remove_favorite.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';

final class _FakeFavoritesRepository implements FavoritesRepository {
  final List<Character> store = <Character>[];
  bool failReads = false;
  bool failWrites = false;
  Duration delay = Duration.zero;

  @override
  Future<List<Character>> getFavorites() async {
    if (failReads) {
      throw const CacheException(technicalMessage: 'read failed');
    }
    return List<Character>.from(store);
  }

  @override
  Future<void> addFavorite(Character character) async {
    await Future<void>.delayed(delay);
    if (failWrites) {
      throw const CacheException(technicalMessage: 'write failed');
    }
    store
      ..removeWhere((Character item) => item.id == character.id)
      ..insert(0, character);
  }

  @override
  Future<void> removeFavorite(int id) async {
    await Future<void>.delayed(delay);
    if (failWrites) {
      throw const CacheException(technicalMessage: 'remove failed');
    }
    store.removeWhere((Character item) => item.id == id);
  }
}

Character _character(int id, String name) => Character(
      id: id,
      name: name,
      status: CharacterStatus.alive,
      species: 'Human',
      type: '',
      gender: CharacterGender.male,
      originName: 'Earth',
      locationName: 'Earth',
      imageUrl: 'https://example.com/$id.png',
      episodeCount: 1,
    );

void main() {
  test('processes double toggle sequentially and prepends newest first',
      () async {
    final repo = _FakeFavoritesRepository()
      ..delay = const Duration(milliseconds: 15);
    final bloc = FavoritesBloc(
      getFavorites: GetFavorites(repo),
      addFavorite: AddFavorite(repo),
      removeFavorite: RemoveFavorite(repo),
    );
    addTearDown(bloc.close);

    bloc
      ..add(const FavoritesStarted())
      ..add(FavoriteToggled(_character(1, 'Rick')))
      ..add(FavoriteToggled(_character(2, 'Morty')));

    await Future<void>.delayed(const Duration(milliseconds: 120));

    expect(bloc.state.status, FavoritesStatus.loaded);
    expect(bloc.state.items.map((Character c) => c.id), <int>[2, 1]);
    expect(bloc.state.isFavorite(1), isTrue);
    expect(bloc.state.isFavorite(2), isTrue);
  });

  test('write error keeps existing items and increments actionErrorNonce',
      () async {
    final repo = _FakeFavoritesRepository();
    final rick = _character(1, 'Rick');
    final morty = _character(2, 'Morty');
    repo.store.add(rick);

    final bloc = FavoritesBloc(
      getFavorites: GetFavorites(repo),
      addFavorite: AddFavorite(repo),
      removeFavorite: RemoveFavorite(repo),
    );
    addTearDown(bloc.close);

    bloc.add(const FavoritesStarted());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    repo.failWrites = true;
    bloc
      ..add(FavoriteToggled(morty))
      ..add(FavoriteToggled(morty));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.status, FavoritesStatus.loaded);
    expect(bloc.state.items, <Character>[rick]);
    expect(bloc.state.actionError, isA<CacheException>());
    expect(bloc.state.actionErrorNonce, 2);
  });

  test('blocks writes after initial read failure and allows retry', () async {
    final repo = _FakeFavoritesRepository()..failReads = true;
    final bloc = FavoritesBloc(
      getFavorites: GetFavorites(repo),
      addFavorite: AddFavorite(repo),
      removeFavorite: RemoveFavorite(repo),
    );
    addTearDown(bloc.close);

    bloc
      ..add(const FavoritesStarted())
      ..add(FavoriteToggled(_character(1, 'Rick')));
    await Future<void>.delayed(const Duration(milliseconds: 25));

    expect(bloc.state.status, FavoritesStatus.failure);
    expect(repo.store, isEmpty);

    repo.failReads = false;
    bloc.add(const FavoritesStarted());
    await Future<void>.delayed(const Duration(milliseconds: 25));

    expect(bloc.state.status, FavoritesStatus.loaded);
  });
}
