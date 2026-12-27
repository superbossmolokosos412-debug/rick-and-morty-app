import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';

enum CharactersStatus { initial, loading, success, empty, failure }

const Object _charactersSentinel = Object();

final class CharactersState extends Equatable {
  CharactersState({
    this.status = CharactersStatus.initial,
    List<Character> characters = const <Character>[],
    this.query = '',
    this.currentPage = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
    this.isLoadingMore = false,
    this.generation = 0,
    this.error,
    this.paginationError,
    this.actionError,
    this.actionErrorNonce = 0,
  }) : characters = List<Character>.unmodifiable(characters);

  final CharactersStatus status;
  final List<Character> characters;
  final String query;
  final int currentPage;
  final int totalPages;
  final bool hasNextPage;
  final bool isLoadingMore;
  final int generation;
  final AppException? error;
  final AppException? paginationError;
  final AppException? actionError;
  final int actionErrorNonce;

  CharactersState copyWith({
    CharactersStatus? status,
    List<Character>? characters,
    String? query,
    int? currentPage,
    int? totalPages,
    bool? hasNextPage,
    bool? isLoadingMore,
    int? generation,
    Object? error = _charactersSentinel,
    Object? paginationError = _charactersSentinel,
    Object? actionError = _charactersSentinel,
    int? actionErrorNonce,
  }) {
    return CharactersState(
      status: status ?? this.status,
      characters: characters ?? this.characters,
      query: query ?? this.query,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      generation: generation ?? this.generation,
      error: identical(error, _charactersSentinel)
          ? this.error
          : error as AppException?,
      paginationError: identical(paginationError, _charactersSentinel)
          ? this.paginationError
          : paginationError as AppException?,
      actionError: identical(actionError, _charactersSentinel)
          ? this.actionError
          : actionError as AppException?,
      actionErrorNonce: actionErrorNonce ?? this.actionErrorNonce,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        characters,
        query,
        currentPage,
        totalPages,
        hasNextPage,
        isLoadingMore,
        generation,
        error,
        paginationError,
        actionError,
        actionErrorNonce,
      ];
}
