import 'package:rick_and_morty_app/core/constants/storage_constants.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/data/models/character_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class FavoritesLocalDataSource {
  Future<List<CharacterModel>> getFavorites();

  Future<void> addFavorite(CharacterModel character);

  Future<void> removeFavorite(int id);
}

final class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl(this._prefs);

  final SharedPreferencesAsync _prefs;

  @override
  Future<List<CharacterModel>> getFavorites() async {
    final rawList = await _readStringList();
    if (rawList == null || rawList.isEmpty) {
      return const <CharacterModel>[];
    }

    final result = <CharacterModel>[];
    for (final String raw in rawList) {
      try {
        result.add(CharacterModel.decode(raw));
      } on ParsingException {
        // Skip corrupted record so the rest of favorites stays readable.
      }
    }
    return result;
  }

  @override
  Future<void> addFavorite(CharacterModel character) async {
    final current = await getFavorites();
    final updated = <CharacterModel>[
      character,
      ...current.where((CharacterModel item) => item.id != character.id),
    ];
    await _writeStringList(updated);
  }

  @override
  Future<void> removeFavorite(int id) async {
    final current = await getFavorites();
    final updated = current
        .where((CharacterModel item) => item.id != id)
        .toList(growable: false);
    if (updated.length == current.length) {
      return;
    }
    await _writeStringList(updated);
  }

  Future<List<String>?> _readStringList() async {
    try {
      return await _prefs.getStringList(StorageConstants.favoritesKey);
    } on Exception catch (error) {
      throw CacheException(
        technicalMessage: 'Failed to read favorites: $error',
      );
    } on TypeError catch (error) {
      throw CacheException(
        technicalMessage: 'Favorites storage has unexpected type: $error',
      );
    }
  }

  Future<void> _writeStringList(List<CharacterModel> favorites) async {
    final encoded = favorites
        .map((CharacterModel item) => item.encode())
        .toList(growable: false);
    try {
      await _prefs.setStringList(StorageConstants.favoritesKey, encoded);
    } on Exception catch (error) {
      throw CacheException(
        technicalMessage: 'Failed to write favorites: $error',
      );
    } on TypeError catch (error) {
      throw CacheException(
        technicalMessage: 'Favorites storage rejected write: $error',
      );
    }
  }
}
