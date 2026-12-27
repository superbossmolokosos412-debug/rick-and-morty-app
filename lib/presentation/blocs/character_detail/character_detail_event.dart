import 'package:equatable/equatable.dart';

sealed class CharacterDetailEvent extends Equatable {
  const CharacterDetailEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class CharacterDetailRequested extends CharacterDetailEvent {
  const CharacterDetailRequested(this.id);

  final int id;

  @override
  List<Object?> get props => <Object?>[id];
}
