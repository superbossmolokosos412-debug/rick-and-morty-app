import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/entities/characters_page.dart';

abstract interface class CharacterRepository {
  Future<CharactersPage> getCharacters({
    required int page,
    String? name,
  });

  Future<Character> getCharacterById(int id);
}
