import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/core/error/request_cancelled_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/usecases/get_character_detail.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_state.dart';

final class CharacterDetailBloc
    extends Bloc<CharacterDetailEvent, CharacterDetailState> {
  CharacterDetailBloc({
    required GetCharacterDetail getCharacterDetail,
    Character? previewCharacter,
  })  : _getCharacterDetail = getCharacterDetail,
        _previewCharacter = previewCharacter,
        super(CharacterDetailState(character: previewCharacter)) {
    on<CharacterDetailRequested>(
      _onRequested,
      transformer: restartable(),
    );
  }

  final GetCharacterDetail _getCharacterDetail;
  final Character? _previewCharacter;

  Future<void> _onRequested(
    CharacterDetailRequested event,
    Emitter<CharacterDetailState> emit,
  ) async {
    final fallbackCharacter = state.character ?? _previewCharacter;
    final hasPreview = fallbackCharacter != null;

    emit(
      state.copyWith(
        status: hasPreview
            ? CharacterDetailStatus.success
            : CharacterDetailStatus.loading,
        isRefreshing: hasPreview,
        character: fallbackCharacter,
        isOfflineFallback: state.isOfflineFallback,
        error: state.isOfflineFallback ? state.error : null,
      ),
    );

    try {
      final fresh = await _getCharacterDetail(event.id);
      if (emit.isDone) {
        return;
      }
      emit(
        CharacterDetailState(
          status: CharacterDetailStatus.success,
          character: fresh,
        ),
      );
    } on RequestCancelledException {
      return;
    } on NotFoundException catch (error) {
      if (emit.isDone) {
        return;
      }
      emit(
        CharacterDetailState(
          status: CharacterDetailStatus.failure,
          error: error,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) {
        return;
      }
      _emitErrorOrFallback(error, fallbackCharacter, emit);
    } on Exception catch (error) {
      if (emit.isDone) {
        return;
      }
      _emitErrorOrFallback(
        ServerException(technicalMessage: 'Unexpected error: $error'),
        fallbackCharacter,
        emit,
      );
    }
  }

  void _emitErrorOrFallback(
    AppException error,
    Character? fallbackCharacter,
    Emitter<CharacterDetailState> emit,
  ) {
    if (fallbackCharacter != null) {
      emit(
        state.copyWith(
          status: CharacterDetailStatus.success,
          isRefreshing: false,
          character: fallbackCharacter,
          isOfflineFallback: true,
          error: error,
        ),
      );
      return;
    }
    emit(
      CharacterDetailState(
        status: CharacterDetailStatus.failure,
        error: error,
      ),
    );
  }
}
