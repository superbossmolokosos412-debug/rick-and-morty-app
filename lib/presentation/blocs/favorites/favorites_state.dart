import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';

enum FavoritesStatus { initial, loading, loaded, failure }

const Object _favoritesSentinel = Object();

final class FavoritesState extends Equatable {
  FavoritesState({
    this.status = FavoritesStatus.initial,
    List<Character> items = const <Character>[],
    this.error,
    this.actionError,
    this.actionErrorNonce = 0,
  })  : items = List<Character>.unmodifiable(items),
        favoriteIds = Set<int>.unmodifiable(
          items.map((Character character) => character.id),
        );

  final FavoritesStatus status;
  final List<Character> items;
  final Set<int> favoriteIds;
  final AppException? error;
  final AppException? actionError;
  final int actionErrorNonce;

  bool isFavorite(int id) => favoriteIds.contains(id);

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<Character>? items,
    Object? error = _favoritesSentinel,
    Object? actionError = _favoritesSentinel,
    int? actionErrorNonce,
  }) {
    return FavoritesState(
      status: status ?? this.status,
      items: items ?? this.items,
      error: identical(error, _favoritesSentinel)
          ? this.error
          : error as AppException?,
      actionError: identical(actionError, _favoritesSentinel)
          ? this.actionError
          : actionError as AppException?,
      actionErrorNonce: actionErrorNonce ?? this.actionErrorNonce,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        items,
        error,
        actionError,
        actionErrorNonce,
      ];
}
