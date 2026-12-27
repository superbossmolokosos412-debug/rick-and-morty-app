import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';

sealed class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class FavoritesStarted extends FavoritesEvent {
  const FavoritesStarted();
}

final class FavoriteToggled extends FavoritesEvent {
  const FavoriteToggled(this.character);

  final Character character;

  @override
  List<Object?> get props => <Object?>[character];
}

final class FavoriteRemoved extends FavoritesEvent {
  const FavoriteRemoved(this.id);

  final int id;

  @override
  List<Object?> get props => <Object?>[id];
}
