import 'package:rick_and_morty_app/domain/entities/characters_page.dart';
import 'package:rick_and_morty_app/domain/repositories/character_repository.dart';

final class GetCharacters {
  const GetCharacters(this._repository);

  final CharacterRepository _repository;

  Future<CharactersPage> call({
    required int page,
    String? query,
  }) {
    final normalizedPage = page < 1 ? 1 : page;
    final trimmed = query?.trim();
    final normalizedQuery = trimmed == null || trimmed.isEmpty ? null : trimmed;

    return _repository.getCharacters(
      page: normalizedPage,
      name: normalizedQuery,
    );
  }
}
