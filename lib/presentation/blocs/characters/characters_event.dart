import 'package:equatable/equatable.dart';

sealed class CharactersEvent extends Equatable {
  const CharactersEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class CharactersStarted extends CharactersEvent {
  const CharactersStarted();
}

final class CharactersRefreshed extends CharactersEvent {
  const CharactersRefreshed();
}

final class CharactersSearchChanged extends CharactersEvent {
  const CharactersSearchChanged(
    this.query, {
    this.immediate = false,
  });

  final String query;
  final bool immediate;

  @override
  List<Object?> get props => <Object?>[query, immediate];
}

final class CharactersNextPageRequested extends CharactersEvent {
  const CharactersNextPageRequested();
}
