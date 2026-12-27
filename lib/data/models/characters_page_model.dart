import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/data/models/character_model.dart';
import 'package:rick_and_morty_app/domain/entities/characters_page.dart';

final class CharactersPageModel {
  const CharactersPageModel({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.hasNextPage,
  });

  const CharactersPageModel.empty({
    this.currentPage = 1,
    this.totalPages = 0,
  })  : items = const <CharacterModel>[],
        hasNextPage = false;

  factory CharactersPageModel.fromJson(
    Map<String, dynamic> json, {
    required int currentPage,
  }) {
    final Object? infoRaw = json['info'];
    final Object? resultsRaw = json['results'];
    if (infoRaw is! Map<String, dynamic> || resultsRaw is! List<Object?>) {
      throw const ParsingException(
        technicalMessage: 'Invalid characters page structure.',
      );
    }

    final Object? rawPages = infoRaw['pages'];
    final totalPages = rawPages is int ? rawPages : 0;
    final hasNextPage = infoRaw['next'] != null;

    final items = <CharacterModel>[];
    for (final Object? element in resultsRaw) {
      if (element is! Map<String, dynamic>) {
        throw const ParsingException(
          technicalMessage: 'Character list element is not a JSON object.',
        );
      }
      items.add(CharacterModel.fromJson(element));
    }

    return CharactersPageModel(
      items: items,
      currentPage: currentPage,
      totalPages: totalPages,
      hasNextPage: hasNextPage,
    );
  }

  final List<CharacterModel> items;
  final int currentPage;
  final int totalPages;
  final bool hasNextPage;

  CharactersPage toEntity() {
    return CharactersPage(
      items: items
          .map((CharacterModel model) => model.toEntity())
          .toList(growable: false),
      currentPage: currentPage,
      totalPages: totalPages,
      hasNextPage: hasNextPage,
    );
  }
}
