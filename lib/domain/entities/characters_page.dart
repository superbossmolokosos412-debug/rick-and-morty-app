import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';

final class CharactersPage extends Equatable {
  const CharactersPage({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.hasNextPage,
  });

  final List<Character> items;
  final int currentPage;
  final int totalPages;
  final bool hasNextPage;

  @override
  List<Object?> get props => <Object?>[
        items,
        currentPage,
        totalPages,
        hasNextPage,
      ];
}
