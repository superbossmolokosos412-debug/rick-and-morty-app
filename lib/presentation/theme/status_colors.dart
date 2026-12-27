import 'package:flutter/material.dart';

@immutable
final class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.alive,
    required this.dead,
    required this.unknown,
  });

  final Color alive;
  final Color dead;
  final Color unknown;

  static const StatusColors dark = StatusColors(
    alive: Color(0xFF55E673),
    dead: Color(0xFFFF6B6B),
    unknown: Color(0xFF9AA3B2),
  );

  @override
  StatusColors copyWith({
    Color? alive,
    Color? dead,
    Color? unknown,
  }) {
    return StatusColors(
      alive: alive ?? this.alive,
      dead: dead ?? this.dead,
      unknown: unknown ?? this.unknown,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) {
      return this;
    }
    return StatusColors(
      alive: Color.lerp(alive, other.alive, t) ?? alive,
      dead: Color.lerp(dead, other.dead, t) ?? dead,
      unknown: Color.lerp(unknown, other.unknown, t) ?? unknown,
    );
  }
}

extension StatusColorsContext on BuildContext {
  StatusColors get statusColors =>
      Theme.of(this).extension<StatusColors>() ?? StatusColors.dark;
}
