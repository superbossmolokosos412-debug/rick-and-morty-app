import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/data/datasources/favorites_local_data_source.dart';
import 'package:rick_and_morty_app/data/models/character_model.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/entities/character_gender.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('CharacterModel.fromJson', () {
    test('parses valid API payload including episodeCount', () {
      final model = CharacterModel.fromJson(<String, dynamic>{
        'id': 1,
        'name': 'Rick Sanchez',
        'status': 'Alive',
        'species': 'Human',
        'type': '',
        'gender': 'Male',
        'origin': <String, dynamic>{'name': 'Earth (C-137)', 'url': ''},
        'location': <String, dynamic>{'name': 'Citadel of Ricks', 'url': ''},
        'image': 'https://example.com/rick.png',
        'episode': <String>['ep1', 'ep2', 'ep3'],
      });

      expect(model.id, 1);
      expect(model.name, 'Rick Sanchez');
      expect(model.status, CharacterStatus.alive);
      expect(model.type, isEmpty);
      expect(model.gender, CharacterGender.male);
      expect(model.originName, 'Earth (C-137)');
      expect(model.locationName, 'Citadel of Ricks');
      expect(model.episodeCount, 3);
    });

    test(
        'falls back safely on unrecognized enums and wrong-typed optional fields',
        () {
      final model = CharacterModel.fromJson(<String, dynamic>{
        'id': 2,
        'name': 12345,
        'status': 'Quantum',
        'gender': 'Fluidic',
        'episode': 'not-a-list',
      });

      expect(model.name, '');
      expect(model.status, CharacterStatus.unknown);
      expect(model.gender, CharacterGender.unknown);
      expect(model.originName, '');
      expect(model.locationName, '');
      expect(model.episodeCount, 0);
    });

    test('throws ParsingException when id is missing or invalid', () {
      expect(
        () => CharacterModel.fromJson(<String, dynamic>{'name': 'No Id'}),
        throwsA(isA<ParsingException>()),
      );
      expect(
        () => CharacterModel.fromJson(<String, dynamic>{'id': '1'}),
        throwsA(isA<ParsingException>()),
      );
    });

    test('encode -> decode roundtrip preserves all fields', () {
      const entity = Character(
        id: 7,
        name: 'Summer Smith',
        status: CharacterStatus.alive,
        species: 'Human',
        type: 'Clone',
        gender: CharacterGender.female,
        originName: 'Earth',
        locationName: 'Earth',
        imageUrl: 'https://example.com/summer.png',
        episodeCount: 42,
      );

      final encoded = CharacterModel.fromEntity(entity).encode();
      final decoded = CharacterModel.decode(encoded).toEntity();
      expect(decoded, entity);
    });
  });

  group('FavoritesLocalDataSourceImpl', () {
    test('skips corrupted JSON entry when reading list', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        'favorite_characters_v1': <String>[
          '{not-valid-json',
          jsonEncode(<String, dynamic>{
            'id': 42,
            'name': 'Morty Smith',
            'status': 'alive',
            'species': 'Human',
            'type': '',
            'gender': 'male',
            'originName': 'unknown',
            'locationName': 'Earth',
            'imageUrl': 'https://example.com/morty.png',
            'episodeCount': 51,
          }),
        ],
      });

      final dataSource = FavoritesLocalDataSourceImpl(SharedPreferencesAsync());
      final items = await dataSource.getFavorites();

      expect(items, hasLength(1));
      expect(items.first.id, 42);
      expect(items.first.name, 'Morty Smith');
    });

    test('removeFavorite is idempotent when id does not exist', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();

      final dataSource = FavoritesLocalDataSourceImpl(SharedPreferencesAsync());
      await dataSource.removeFavorite(999);
      expect(await dataSource.getFavorites(), isEmpty);
    });
  });
}
