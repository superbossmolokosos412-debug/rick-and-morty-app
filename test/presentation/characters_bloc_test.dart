import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/entities/character_gender.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';
import 'package:rick_and_morty_app/domain/entities/characters_page.dart';
import 'package:rick_and_morty_app/domain/repositories/character_repository.dart';
import 'package:rick_and_morty_app/domain/usecases/get_characters.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_state.dart';

final class _FakeCharacterRepository implements CharacterRepository {
  final List<String?> recordedQueries = <String?>[];
  Future<CharactersPage> Function(int page, String? name)? onGetCharacters;

  @override
  Future<CharactersPage> getCharacters({
    required int page,
    String? name,
  }) async {
    recordedQueries.add(name);
    if (onGetCharacters != null) {
      return onGetCharacters!(page, name);
    }
    return CharactersPage(
      items: <Character>[_character(page * 100 + 1, 'Item $page')],
      currentPage: page,
      totalPages: 2,
      hasNextPage: page < 2,
    );
  }

  @override
  Future<Character> getCharacterById(int id) async =>
      _character(id, 'Item $id');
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
  test('merges pages on pagination and deduplicates by id', () async {
    final repo = _FakeCharacterRepository()
      ..onGetCharacters = (int page, String? name) async {
        if (page == 1) {
          return CharactersPage(
            items: <Character>[_character(1, 'Rick'), _character(2, 'Morty')],
            currentPage: 1,
            totalPages: 2,
            hasNextPage: true,
          );
        }
        return CharactersPage(
          items: <Character>[
            _character(2, 'Morty dup'),
            _character(3, 'Summer')
          ],
          currentPage: 2,
          totalPages: 2,
          hasNextPage: false,
        );
      };
    final bloc = CharactersBloc(getCharacters: GetCharacters(repo));
    addTearDown(bloc.close);

    bloc.add(const CharactersStarted());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    bloc.add(const CharactersNextPageRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.characters.map((Character c) => c.id), <int>[1, 2, 3]);
    expect(bloc.state.hasNextPage, isFalse);
  });

  test('immediate clear cancels pending debounced search', () async {
    final repo = _FakeCharacterRepository();
    final bloc = CharactersBloc(
      getCharacters: GetCharacters(repo),
      debounceDuration: const Duration(milliseconds: 60),
    );
    addTearDown(bloc.close);

    bloc
      ..add(const CharactersSearchChanged('Rick'))
      ..add(const CharactersSearchChanged('', immediate: true));

    await Future<void>.delayed(const Duration(milliseconds: 120));

    expect(repo.recordedQueries, <String?>[null]);
    expect(bloc.state.query, isEmpty);
    expect(bloc.state.status, CharactersStatus.success);
  });

  test('ignores stale page 2 response after refresh increments generation',
      () async {
    final repo = _FakeCharacterRepository();
    final page2Completer = Completer<CharactersPage>();

    repo.onGetCharacters = (int page, String? name) {
      if (page == 2) {
        return page2Completer.future;
      }
      return Future<CharactersPage>.value(
        CharactersPage(
          items: <Character>[_character(1, 'Fresh Rick')],
          currentPage: 1,
          totalPages: 2,
          hasNextPage: true,
        ),
      );
    };

    final bloc = CharactersBloc(getCharacters: GetCharacters(repo));
    addTearDown(bloc.close);

    bloc.add(const CharactersStarted());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    bloc.add(const CharactersNextPageRequested());
    await Future<void>.delayed(const Duration(milliseconds: 10));

    bloc.add(const CharactersRefreshed());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    page2Completer.complete(
      CharactersPage(
        items: <Character>[_character(999, 'Stale Morty')],
        currentPage: 2,
        totalPages: 2,
        hasNextPage: false,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.characters.map((Character c) => c.id), <int>[1]);
    expect(bloc.state.currentPage, 1);
  });

  test('keeps list and sets paginationError on page 2 failure', () async {
    final repo = _FakeCharacterRepository()
      ..onGetCharacters = (int page, String? name) async {
        if (page == 2) {
          throw const NetworkException(technicalMessage: 'offline');
        }
        return CharactersPage(
          items: <Character>[_character(1, 'Rick')],
          currentPage: 1,
          totalPages: 2,
          hasNextPage: true,
        );
      };

    final bloc = CharactersBloc(getCharacters: GetCharacters(repo));
    addTearDown(bloc.close);

    bloc.add(const CharactersStarted());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    bloc.add(const CharactersNextPageRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.status, CharactersStatus.success);
    expect(bloc.state.characters, hasLength(1));
    expect(bloc.state.paginationError, isA<NetworkException>());
    expect(bloc.state.isLoadingMore, isFalse);
  });
}
