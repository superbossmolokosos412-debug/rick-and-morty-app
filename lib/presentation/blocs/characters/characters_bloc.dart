import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/core/error/request_cancelled_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/usecases/get_characters.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_state.dart';

final class CharactersBloc extends Bloc<CharactersEvent, CharactersState> {
  CharactersBloc({
    required GetCharacters getCharacters,
    Duration debounceDuration = const Duration(milliseconds: 400),
  })  : _getCharacters = getCharacters,
        _debounceDuration = debounceDuration,
        super(CharactersState()) {
    on<CharactersStarted>(_onStarted, transformer: restartable());
    on<CharactersRefreshed>(_onRefreshed, transformer: restartable());
    on<CharactersSearchChanged>(
      _onSearchChanged,
      transformer: _searchTransformer(),
    );
    on<CharactersNextPageRequested>(
      _onNextPageRequested,
      transformer: droppable(),
    );
  }

  final GetCharacters _getCharacters;
  final Duration _debounceDuration;

  EventTransformer<CharactersSearchChanged> _searchTransformer() {
    return (
      Stream<CharactersSearchChanged> events,
      EventMapper<CharactersSearchChanged> mapper,
    ) {
      return restartable<CharactersSearchChanged>()(
        events.distinct(_isDuplicateSearchEvent),
        mapper,
      );
    };
  }

  static bool _isDuplicateSearchEvent(
    CharactersSearchChanged previous,
    CharactersSearchChanged current,
  ) {
    return !current.immediate && previous.query.trim() == current.query.trim();
  }

  Future<void> _onStarted(
    CharactersStarted event,
    Emitter<CharactersState> emit,
  ) {
    return _loadFirstPage(
      query: state.query,
      keepExistingOnError: false,
      emit: emit,
    );
  }

  Future<void> _onRefreshed(
    CharactersRefreshed event,
    Emitter<CharactersState> emit,
  ) {
    return _loadFirstPage(
      query: state.query,
      keepExistingOnError: state.characters.isNotEmpty,
      emit: emit,
    );
  }

  Future<void> _onSearchChanged(
    CharactersSearchChanged event,
    Emitter<CharactersState> emit,
  ) async {
    final trimmed = event.query.trim();

    if (!event.immediate && trimmed.isNotEmpty) {
      await Future<void>.delayed(_debounceDuration);
      if (emit.isDone) {
        return;
      }
    }

    if (!event.immediate &&
        trimmed == state.query &&
        state.status != CharactersStatus.initial) {
      return;
    }

    await _loadFirstPage(
      query: trimmed,
      keepExistingOnError: false,
      emit: emit,
    );
  }

  Future<void> _loadFirstPage({
    required String query,
    required bool keepExistingOnError,
    required Emitter<CharactersState> emit,
  }) async {
    final capturedGeneration = state.generation + 1;

    emit(
      state.copyWith(
        status: keepExistingOnError ? state.status : CharactersStatus.loading,
        query: query,
        generation: capturedGeneration,
        isLoadingMore: false,
        error: null,
        paginationError: null,
      ),
    );

    try {
      final page = await _getCharacters(
        page: 1,
        query: query.isEmpty ? null : query,
      );
      if (capturedGeneration != state.generation || emit.isDone) {
        return;
      }

      final uniqueItems = _deduplicate(page.items);
      if (uniqueItems.isEmpty) {
        emit(
          state.copyWith(
            status: CharactersStatus.empty,
            characters: const <Character>[],
            currentPage: page.currentPage,
            totalPages: page.totalPages,
            hasNextPage: false,
            isLoadingMore: false,
            error: null,
            paginationError: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: CharactersStatus.success,
            characters: uniqueItems,
            currentPage: page.currentPage,
            totalPages: page.totalPages,
            hasNextPage: page.hasNextPage,
            isLoadingMore: false,
            error: null,
            paginationError: null,
          ),
        );
      }
    } on RequestCancelledException {
      return;
    } on AppException catch (error) {
      if (capturedGeneration != state.generation || emit.isDone) {
        return;
      }
      _emitFirstPageError(
        error,
        keepExistingOnError: keepExistingOnError,
        emit: emit,
      );
    } on Exception catch (error) {
      if (capturedGeneration != state.generation || emit.isDone) {
        return;
      }
      _emitFirstPageError(
        ServerException(technicalMessage: 'Unexpected error: $error'),
        keepExistingOnError: keepExistingOnError,
        emit: emit,
      );
    }
  }

  void _emitFirstPageError(
    AppException error, {
    required bool keepExistingOnError,
    required Emitter<CharactersState> emit,
  }) {
    if (keepExistingOnError && state.characters.isNotEmpty) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          actionError: error,
          actionErrorNonce: state.actionErrorNonce + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: CharactersStatus.failure,
        isLoadingMore: false,
        error: error,
        paginationError: null,
      ),
    );
  }

  Future<void> _onNextPageRequested(
    CharactersNextPageRequested event,
    Emitter<CharactersState> emit,
  ) async {
    if (state.status != CharactersStatus.success ||
        !state.hasNextPage ||
        state.isLoadingMore ||
        state.characters.isEmpty) {
      return;
    }

    final capturedGeneration = state.generation;
    final capturedQuery = state.query;
    final nextPage = state.currentPage + 1;

    emit(
      state.copyWith(
        isLoadingMore: true,
        paginationError: null,
      ),
    );

    try {
      final page = await _getCharacters(
        page: nextPage,
        query: capturedQuery.isEmpty ? null : capturedQuery,
      );
      if (capturedGeneration != state.generation ||
          capturedQuery != state.query ||
          emit.isDone) {
        return;
      }

      final merged = _deduplicate(
        <Character>[...state.characters, ...page.items],
      );
      emit(
        state.copyWith(
          status: CharactersStatus.success,
          characters: merged,
          currentPage: page.currentPage,
          totalPages: page.totalPages,
          hasNextPage: page.hasNextPage,
          paginationError: null,
        ),
      );
    } on RequestCancelledException {
      return;
    } on AppException catch (error) {
      if (capturedGeneration != state.generation ||
          capturedQuery != state.query ||
          emit.isDone) {
        return;
      }
      emit(
        state.copyWith(
          paginationError: error,
          actionError: error,
          actionErrorNonce: state.actionErrorNonce + 1,
        ),
      );
    } on Exception catch (error) {
      if (capturedGeneration != state.generation ||
          capturedQuery != state.query ||
          emit.isDone) {
        return;
      }
      final wrapped = ServerException(
        technicalMessage: 'Unexpected error: $error',
      );
      emit(
        state.copyWith(
          paginationError: wrapped,
          actionError: wrapped,
          actionErrorNonce: state.actionErrorNonce + 1,
        ),
      );
    } finally {
      if (capturedGeneration == state.generation &&
          !emit.isDone &&
          state.isLoadingMore) {
        emit(state.copyWith(isLoadingMore: false));
      }
    }
  }

  List<Character> _deduplicate(List<Character> source) {
    final seen = <int>{};
    final result = <Character>[];
    for (final Character character in source) {
      if (seen.add(character.id)) {
        result.add(character);
      }
    }
    return result;
  }
}
