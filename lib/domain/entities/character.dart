import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/domain/entities/character_gender.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';

final class Character extends Equatable {
  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.originName,
    required this.locationName,
    required this.imageUrl,
    required this.episodeCount,
  });

  final int id;
  final String name;
  final CharacterStatus status;
  final String species;
  final String type;
  final CharacterGender gender;
  final String originName;
  final String locationName;
  final String imageUrl;
  final int episodeCount;

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        status,
        species,
        type,
        gender,
        originName,
        locationName,
        imageUrl,
        episodeCount,
      ];
}
