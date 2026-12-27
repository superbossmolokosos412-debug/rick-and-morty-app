import 'package:flutter/material.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';
import 'package:rick_and_morty_app/presentation/theme/status_colors.dart';
import 'package:rick_and_morty_app/presentation/utils/character_formatters.dart';

final class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.status,
    this.species,
    this.compact = true,
    super.key,
  });

  final CharacterStatus status;
  final String? species;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = context.statusColors;
    final dotColor = switch (status) {
      CharacterStatus.alive => statusColors.alive,
      CharacterStatus.dead => statusColors.dead,
      CharacterStatus.unknown => statusColors.unknown,
    };

    final statusText = CharacterFormatters.statusLabel(status);
    final label = species != null && species!.isNotEmpty
        ? '$statusText • $species'
        : statusText;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          label: 'Статус: $statusText',
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );

    if (compact) {
      return row;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: row,
    );
  }
}
