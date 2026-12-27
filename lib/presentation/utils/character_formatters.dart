import 'package:rick_and_morty_app/domain/entities/character_gender.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';

abstract final class CharacterFormatters {
  static String statusLabel(CharacterStatus status) {
    return switch (status) {
      CharacterStatus.alive => 'Жив',
      CharacterStatus.dead => 'Мёртв',
      CharacterStatus.unknown => 'Неизвестно',
    };
  }

  static String genderLabel(CharacterGender gender) {
    return switch (gender) {
      CharacterGender.female => 'Женский',
      CharacterGender.male => 'Мужской',
      CharacterGender.genderless => 'Бесполый',
      CharacterGender.unknown => 'Неизвестно',
    };
  }

  static String locationLabel(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'unknown') {
      return 'Неизвестно';
    }
    return trimmed;
  }
}
