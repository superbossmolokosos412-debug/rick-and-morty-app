import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/usecases/add_favorite.dart';
import 'package:rick_and_morty_app/domain/usecases/get_favorites.dart';
import 'package:rick_and_morty_app/domain/usecases/remove_favorite.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';

final class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc({
    required GetFavorites getFavorites,
    required AddFavorite addFavorite,
    required RemoveFavorite removeFavorite,
  })  : _getFavorites = getFavorites,
        _addFavorite = addFavorite,
        _removeFavorite = removeFavorite,
        super(FavoritesState()) {
    on<FavoritesEvent>(_onEvent, transformer: sequential());
  }

  final GetFavorites _getFavorites;
  final AddFavorite _addFavorite;
  final RemoveFavorite _removeFavorite;

  Future<void> _onEvent(
    FavoritesEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    switch (event) {
      case FavoritesStarted():
        await _onStarted(emit);
      case FavoriteToggled(:final character):
        await _onToggled(character, emit);
      case FavoriteRemoved(:final id):
        await _onRemoved(id, emit);
    }
  }

  Future<void> _onStarted(Emitter<FavoritesState> emit) async {
    if (state.status == FavoritesStatus.loaded ||
        state.status == FavoritesStatus.loading) {
      return;
    }

    emit(
      state.copyWith(
        status: FavoritesStatus.loading,
        error: null,
      ),
    );
    try {
      final items = await _getFavorites();
      if (emit.isDone) {
        return;
      }
      emit(
        FavoritesState(
          status: FavoritesStatus.loaded,
          items: items,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) {
        return;
      }
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          error: error,
        ),
      );
    } on Exception catch (error) {
      if (emit.isDone) {
        return;
      }
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          error: CacheException(technicalMessage: error.toString()),
        ),
      );
    }
  }

  Future<void> _onToggled(
    Character character,
    Emitter<FavoritesState> emit,
  ) async {
    if (state.status != FavoritesStatus.loaded) {
      return;
    }

    if (state.isFavorite(character.id)) {
      await _onRemoved(character.id, emit);
      return;
    }

    try {
      await _addFavorite(character);
      if (emit.isDone) {
        return;
      }
      final updated = <Character>[
        character,
        ...state.items.where((Character item) => item.id != character.id),
      ];
      emit(
        state.copyWith(
          items: updated,
          actionError: null,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) {
        return;
      }
      emit(
        state.copyWith(
          actionError: error,
          actionErrorNonce: state.actionErrorNonce + 1,
        ),
      );
    } on Exception catch (error) {
      if (emit.isDone) {
        return;
      }
      emit(
        state.copyWith(
          actionError: CacheException(technicalMessage: error.toString()),
          actionErrorNonce: state.actionErrorNonce + 1,
        ),
      );
    }
  }

  Future<void> _onRemoved(
    int id,
    Emitter<FavoritesState> emit,
  ) async {
    if (state.status != FavoritesStatus.loaded) {
      return;
    }

    try {
      await _removeFavorite(id);
      if (emit.isDone) {
        return;
      }
      final updated = state.items
          .where((Character item) => item.id != id)
          .toList(growable: false);
      emit(
        state.copyWith(
          items: updated,
          actionError: null,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) {
        return;
      }
      emit(
        state.copyWith(
          actionError: error,
          actionErrorNonce: state.actionErrorNonce + 1,
        ),
      );
    } on Exception catch (error) {
      if (emit.isDone) {
        return;
      }
      emit(
        state.copyWith(
          actionError: CacheException(technicalMessage: error.toString()),
          actionErrorNonce: state.actionErrorNonce + 1,
        ),
      );
    }
  }
}
