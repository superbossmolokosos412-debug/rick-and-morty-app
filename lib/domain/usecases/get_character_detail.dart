import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/repositories/character_repository.dart';

final class GetCharacterDetail {
  const GetCharacterDetail(this._repository);

  final CharacterRepository _repository;

  Future<Character> call(int id) => _repository.getCharacterById(id);
}
