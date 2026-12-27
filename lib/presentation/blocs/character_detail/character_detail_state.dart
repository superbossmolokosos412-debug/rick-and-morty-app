import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';

enum CharacterDetailStatus { loading, success, failure }

const Object _detailSentinel = Object();

final class CharacterDetailState extends Equatable {
  const CharacterDetailState({
    this.status = CharacterDetailStatus.loading,
    this.isRefreshing = false,
    this.character,
    this.isOfflineFallback = false,
    this.error,
  });

  final CharacterDetailStatus status;
  final bool isRefreshing;
  final Character? character;
  final bool isOfflineFallback;
  final AppException? error;

  CharacterDetailState copyWith({
    CharacterDetailStatus? status,
    bool? isRefreshing,
    Object? character = _detailSentinel,
    bool? isOfflineFallback,
    Object? error = _detailSentinel,
  }) {
    return CharacterDetailState(
      status: status ?? this.status,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      character: identical(character, _detailSentinel)
          ? this.character
          : character as Character?,
      isOfflineFallback: isOfflineFallback ?? this.isOfflineFallback,
      error: identical(error, _detailSentinel)
          ? this.error
          : error as AppException?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        isRefreshing,
        character,
        isOfflineFallback,
        error,
      ];
}
