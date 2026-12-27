import 'dart:convert';

import 'package:rick_and_morty_app/core/error/app_exception.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/entities/character_gender.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';

final class CharacterModel {
  const CharacterModel({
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

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    try {
      final Object? rawId = json['id'];
      if (rawId is! int) {
        throw const ParsingException(
          technicalMessage: 'Missing required int field "id".',
        );
      }

      return CharacterModel(
        id: rawId,
        name: _asString(json['name']),
        status: _statusFromApi(_asStringOrNull(json['status'])),
        species: _asString(json['species']),
        type: _asString(json['type']),
        gender: _genderFromApi(_asStringOrNull(json['gender'])),
        originName: _nestedName(json['origin']),
        locationName: _nestedName(json['location']),
        imageUrl: _asString(json['image']),
        episodeCount: _listLength(json['episode']),
      );
    } on ParsingException {
      rethrow;
    } on FormatException catch (error) {
      throw ParsingException(
        technicalMessage: 'Failed to parse CharacterModel: $error',
      );
    } on TypeError catch (error) {
      throw ParsingException(
        technicalMessage: 'Failed to parse CharacterModel: $error',
      );
    }
  }

  factory CharacterModel.fromCacheJson(Map<String, dynamic> json) {
    try {
      final Object? rawId = json['id'];
      if (rawId is! int) {
        throw const ParsingException(
          technicalMessage: 'Cached character has no int "id".',
        );
      }

      return CharacterModel(
        id: rawId,
        name: _asString(json['name']),
        status: _statusFromName(_asStringOrNull(json['status'])),
        species: _asString(json['species']),
        type: _asString(json['type']),
        gender: _genderFromName(_asStringOrNull(json['gender'])),
        originName: _asString(json['originName']),
        locationName: _asString(json['locationName']),
        imageUrl: _asString(json['imageUrl']),
        episodeCount: _asInt(json['episodeCount']),
      );
    } on ParsingException {
      rethrow;
    } on FormatException catch (error) {
      throw ParsingException(
        technicalMessage: 'Failed to parse cached CharacterModel: $error',
      );
    } on TypeError catch (error) {
      throw ParsingException(
        technicalMessage: 'Failed to parse cached CharacterModel: $error',
      );
    }
  }

  factory CharacterModel.decode(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (error) {
      throw ParsingException(
        technicalMessage: 'Cached character is not valid JSON: $error',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ParsingException(
        technicalMessage: 'Cached character is not a JSON object.',
      );
    }
    return CharacterModel.fromCacheJson(decoded);
  }

  factory CharacterModel.fromEntity(Character entity) {
    return CharacterModel(
      id: entity.id,
      name: entity.name,
      status: entity.status,
      species: entity.species,
      type: entity.type,
      gender: entity.gender,
      originName: entity.originName,
      locationName: entity.locationName,
      imageUrl: entity.imageUrl,
      episodeCount: entity.episodeCount,
    );
  }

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

  Map<String, Object?> toCacheJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'status': status.name,
      'species': species,
      'type': type,
      'gender': gender.name,
      'originName': originName,
      'locationName': locationName,
      'imageUrl': imageUrl,
      'episodeCount': episodeCount,
    };
  }

  String encode() => jsonEncode(toCacheJson());

  Character toEntity() {
    return Character(
      id: id,
      name: name,
      status: status,
      species: species,
      type: type,
      gender: gender,
      originName: originName,
      locationName: locationName,
      imageUrl: imageUrl,
      episodeCount: episodeCount,
    );
  }

  static String _asString(Object? raw) => raw is String ? raw : '';

  static String? _asStringOrNull(Object? raw) => raw is String ? raw : null;

  static int _asInt(Object? raw) => raw is int ? raw : 0;

  static int _listLength(Object? raw) {
    if (raw is! List<Object?>) {
      return 0;
    }
    return raw.length;
  }

  static String _nestedName(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      return '';
    }
    return _asString(raw['name']);
  }

  static CharacterStatus _statusFromApi(String? raw) {
    return switch (raw?.toLowerCase()) {
      'alive' => CharacterStatus.alive,
      'dead' => CharacterStatus.dead,
      _ => CharacterStatus.unknown,
    };
  }

  static CharacterGender _genderFromApi(String? raw) {
    return switch (raw?.toLowerCase()) {
      'female' => CharacterGender.female,
      'male' => CharacterGender.male,
      'genderless' => CharacterGender.genderless,
      _ => CharacterGender.unknown,
    };
  }

  static CharacterStatus _statusFromName(String? raw) {
    for (final CharacterStatus value in CharacterStatus.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return CharacterStatus.unknown;
  }

  static CharacterGender _genderFromName(String? raw) {
    for (final CharacterGender value in CharacterGender.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return CharacterGender.unknown;
  }
}
