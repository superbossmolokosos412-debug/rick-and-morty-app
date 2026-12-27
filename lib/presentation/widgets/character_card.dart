import 'package:flutter/material.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/presentation/utils/character_formatters.dart';
import 'package:rick_and_morty_app/presentation/widgets/character_avatar.dart';
import 'package:rick_and_morty_app/presentation/widgets/favorite_button.dart';
import 'package:rick_and_morty_app/presentation/widgets/status_badge.dart';

final class CharacterCard extends StatelessWidget {
  const CharacterCard({
    required this.character,
    required this.heroTag,
    required this.onTap,
    super.key,
  });

  final Character character;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              CharacterAvatar(
                imageUrl: character.imageUrl,
                heroTag: heroTag,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      character.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    StatusBadge(
                      status: character.status,
                      species: character.species,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CharacterFormatters.locationLabel(character.locationName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color:
                            colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              FavoriteButton(character: character),
            ],
          ),
        ),
      ),
    );
  }
}
